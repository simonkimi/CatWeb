use super::*;
use crate::api::dictionary::{Dictionary, open_dictionary};
use rusqlite::{Connection, OptionalExtension, params};
use std::path::Path;

pub(super) struct Store {
    db: Connection,
    dictionaries: HashMap<String, Binding>,
}
struct Binding {
    dictionary: Dictionary,
    table: String,
    entries: HashMap<String, Option<String>>,
    searches: HashMap<String, Value>,
}
fn now() -> i64 {
    chrono::Utc::now().timestamp()
}
fn database(_: rusqlite::Error) -> String {
    "installation database error".into()
}
fn domain_match(host: &str, domain: &str) -> bool {
    host == domain
        || (host.parse::<std::net::IpAddr>().is_err()
            && host.strip_suffix(domain).is_some_and(|s| s.ends_with('.')))
}
impl Store {
    pub(super) fn open(path: &Path) -> Result<Self, String> {
        let db = Connection::open(path).map_err(database)?;
        db.execute_batch("PRAGMA journal_mode=WAL;
 CREATE TABLE IF NOT EXISTS preferences(k TEXT PRIMARY KEY,v TEXT NOT NULL);
 CREATE TABLE IF NOT EXISTS storage(k TEXT PRIMARY KEY,v TEXT NOT NULL);
 CREATE TABLE IF NOT EXISTS cookies(name TEXT,domain TEXT,path TEXT,value TEXT,host_only INTEGER,secure INTEGER,http_only INTEGER,expires INTEGER,PRIMARY KEY(name,domain,path));").map_err(database)?;
        Ok(Self {
            db,
            dictionaries: HashMap::new(),
        })
    }
    pub(super) fn preferences(&self, key: &str, data: Option<String>) -> Result<String, String> {
        if let Some(value) = data {
            if !serde_json::from_str::<Value>(&value).is_ok_and(|v| v.is_object()) {
                return Err("invalid preferences".into());
            }
            self.db
                .execute(
                    "INSERT OR REPLACE INTO preferences(k,v) VALUES(?,?)",
                    params![key, value],
                )
                .map_err(database)?;
            return Ok(value);
        }
        Ok(self
            .db
            .query_row("SELECT v FROM preferences WHERE k=?", [key], |row| {
                row.get(0)
            })
            .optional()
            .map_err(database)?
            .unwrap_or_else(|| "{}".into()))
    }
    pub(super) fn bind(
        &mut self,
        name: &str,
        path: Option<String>,
        table: String,
    ) -> Result<(), String> {
        if let Some(path) = path {
            let dictionary = (*open_dictionary(path).map_err(|e| e.to_string())?).clone();
            self.dictionaries.insert(
                name.into(),
                Binding {
                    dictionary,
                    table,
                    entries: HashMap::new(),
                    searches: HashMap::new(),
                },
            );
        } else {
            self.dictionaries.remove(name);
        }
        Ok(())
    }
    pub(super) fn call(&mut self, q: &Value) -> Result<Value, String> {
        let key = q["key"].as_str().unwrap_or("");
        let op = q["op"].as_str().unwrap_or("");
        let db = &self.db;
        match op {
            "get" | "has" => {
                let raw: Option<String> = db
                    .query_row("SELECT v FROM storage WHERE k=?", [key], |r| r.get(0))
                    .optional()
                    .map_err(database)?;
                if op == "has" {
                    return Ok(json!(raw.is_some()));
                }
                return Ok(match raw {
                    Some(v) => {
                        json!({"value":serde_json::from_str::<Value>(&v).map_err(|e|e.to_string())?})
                    }
                    None => json!({}),
                });
            }
            "set" => {
                db.execute(
                    "INSERT OR REPLACE INTO storage VALUES(?,?)",
                    params![
                        key,
                        q.get("value").ok_or("missing storage value")?.to_string()
                    ],
                )
                .map_err(database)?;
            }
            "remove" => {
                db.execute("DELETE FROM storage WHERE k=?", [key])
                    .map_err(database)?;
            }
            "clear" => {
                db.execute("DELETE FROM storage", []).map_err(database)?;
            }
            "keys" => {
                return Ok(json!(
                    db.prepare("SELECT k FROM storage ORDER BY k")
                        .map_err(database)?
                        .query_map([], |r| r.get::<_, String>(0))
                        .map_err(database)?
                        .collect::<Result<Vec<_>, _>>()
                        .map_err(database)?
                ));
            }
            "lookup" | "search" => {
                let keys = q["keys"].as_array().map(Vec::as_slice).unwrap_or_default();
                let Some(binding) = self.dictionaries.get_mut(key) else {
                    return Ok(json!({"unavailable":true,"values":vec![Value::Null;keys.len()]}));
                };
                if op == "lookup" {
                    let mut out = Vec::new();
                    for k in keys {
                        let k = k.as_str().ok_or("invalid dictionary key")?;
                        if !binding.entries.contains_key(k) {
                            let v = binding.dictionary.lookup(&binding.table, k)?;
                            binding.entries.insert(k.to_owned(), v);
                        }
                        out.push(binding.entries[k].clone());
                    }
                    if binding.entries.len() > 4096 {
                        binding.entries.clear();
                    }
                    return Ok(json!({"values":out}));
                }
                let query = q.to_string();
                if let Some(hit) = binding.searches.get(&query) {
                    return Ok(hit.clone());
                }
                let opt = &q["options"];
                let field = match opt["field"].as_str() {
                    Some("display") => "value",
                    Some("raw") => "key",
                    _ => "any",
                };
                let rows = binding.dictionary.search(
                    &binding.table,
                    q["text"].as_str().unwrap_or(""),
                    field,
                    opt["mode"].as_str().unwrap_or("prefix"),
                    opt["limit"].as_u64().unwrap_or(20) as usize,
                )?;
                let result = json!({"values":rows.into_iter().map(|r|json!({"raw":r.raw,"display":r.display})).collect::<Vec<_>>()});
                if binding.searches.len() >= 256 {
                    binding.searches.clear();
                }
                binding.searches.insert(query, result.clone());
                return Ok(result);
            }
            _ => return Err("unknown storage operation".into()),
        }
        Ok(Value::Null)
    }
    fn purge(&self) -> Result<(), String> {
        self.db
            .execute("DELETE FROM cookies WHERE expires<=?", [now()])
            .map_err(database)?;
        Ok(())
    }
    pub(super) fn save(&self, url: &Url, line: &str, script: bool) -> Result<(), String> {
        let c = cookie::Cookie::parse(line).map_err(|_| "invalid cookie")?;
        let host = url.host_str().ok_or("missing host")?;
        let domain = c.domain().unwrap_or(host).to_ascii_lowercase();
        if !domain_match(host, &domain)
            || (c.domain().is_some()
                && psl::suffix_str(&domain) == Some(domain.as_str())
                && domain != host)
        {
            return Err("cookie domain denied".into());
        }
        let default = url
            .path()
            .rsplit_once('/')
            .map(|(p, _)| p)
            .filter(|p| !p.is_empty())
            .unwrap_or("/");
        let path = c.path().filter(|s| s.starts_with('/')).unwrap_or(default);
        let secure = c.secure() == Some(true);
        if secure && url.scheme() != "https" {
            return Err("secure cookie requires HTTPS".into());
        }
        let name = c.name();
        if name.is_empty()
            || name.contains([';', ',', ' ', '\r', '\n'])
            || c.value().contains(['\r', '\n'])
            || (name.starts_with("__Secure-") && !secure)
            || (name.starts_with("__Host-")
                && (!secure || c.domain().is_some() || c.path() != Some("/")))
        {
            return Err("invalid cookie".into());
        }
        let http = c.http_only() == Some(true);
        if script {
            self.purge()?;
            let protected:bool=self.db.query_row("SELECT EXISTS(SELECT 1 FROM cookies WHERE name=? AND domain=? AND path=? AND http_only=1)",params![name,domain,path],|r|r.get(0)).map_err(database)?;
            if http || protected || c.domain().is_some() {
                return Err("protected cookie".into());
            }
        }
        let expiry = c
            .max_age()
            .map(|d| now().saturating_add(d.whole_seconds()))
            .or_else(|| c.expires_datetime().map(|d| d.unix_timestamp()));
        self.db
            .execute(
                "INSERT OR REPLACE INTO cookies VALUES(?,?,?,?,?,?,?,?)",
                params![
                    name,
                    domain,
                    path,
                    c.value(),
                    c.domain().is_none() || domain == psl::suffix_str(&domain).unwrap_or(""),
                    secure,
                    http,
                    expiry
                ],
            )
            .map_err(database)?;
        self.purge()
    }
    pub(super) fn matching(
        &self,
        url: &Url,
        script: bool,
    ) -> Result<Vec<(String, String)>, String> {
        self.purge()?;
        let host = url.host_str().ok_or("missing host")?;
        let mut stmt=self.db.prepare("SELECT name,value,domain,path,host_only FROM cookies WHERE (NOT secure OR ?1) AND (NOT http_only OR ?2) ORDER BY length(path) DESC,rowid").map_err(database)?;
        let mut rows = stmt
            .query(params![url.scheme() == "https", !script])
            .map_err(database)?;
        let mut pairs = vec![];
        while let Some(row) = rows.next().map_err(database)? {
            let domain: String = row.get(2).map_err(database)?;
            let path: String = row.get(3).map_err(database)?;
            if host != domain
                && (row.get::<_, bool>(4).map_err(database)? || !domain_match(host, &domain))
            {
                continue;
            }
            if url
                .path()
                .strip_prefix(&path)
                .is_some_and(|rest| rest.is_empty() || path.ends_with('/') || rest.starts_with('/'))
            {
                pairs.push((row.get(0).map_err(database)?, row.get(1).map_err(database)?));
            }
        }
        Ok(pairs)
    }
}
