use std::{
    collections::HashSet,
    sync::{Arc, Mutex},
};

use rusqlite::{Connection, OpenFlags, params};

use crate::errors::{PARSER_ERROR, ParseError};
use crate::frb_generated::RustOpaque;

const APPLICATION_ID: i64 = 0x43415444;

/// An independently owned, read-only SQLite dictionary shared between page parses.
#[derive(Clone)]
#[flutter_rust_bridge::frb(opaque)]
pub struct Dictionary {
    connection: Arc<Mutex<Connection>>,
    tables: Arc<HashSet<String>>,
    entry_count: u64,
}

fn error(err: impl std::fmt::Display) -> ParseError {
    ParseError::new(PARSER_ERROR, format!("Dictionary: {err}"))
}

fn identifier(name: &str) -> bool {
    let mut bytes = name.bytes();
    matches!(bytes.next(), Some(b'a'..=b'z' | b'A'..=b'Z' | b'_'))
        && bytes.all(|c| c.is_ascii_alphanumeric() || c == b'_')
        && !name.eq_ignore_ascii_case("version")
}

fn normalize(text: &str) -> String {
    text.trim().to_lowercase()
}

/// Import all top-level string maps in one transaction, then atomically replace the target.
pub fn import_dictionary(json_path: String, sqlite_path: String) -> Result<u64, ParseError> {
    let file: serde_json::Value =
        serde_json::from_reader(std::fs::File::open(json_path).map_err(error)?).map_err(error)?;
    let object = file
        .as_object()
        .ok_or_else(|| error("expected a JSON object"))?;
    if object.get("version").and_then(serde_json::Value::as_u64) != Some(1) {
        return Err(error("version must be the number 1"));
    }
    let target = std::path::Path::new(&sqlite_path);
    let parent = target
        .parent()
        .filter(|p| !p.as_os_str().is_empty())
        .unwrap_or(std::path::Path::new("."));
    let temporary = tempfile::NamedTempFile::new_in(parent).map_err(error)?;
    let mut connection = Connection::open(temporary.path()).map_err(error)?;
    let transaction = connection.transaction().map_err(error)?;
    transaction
        .pragma_update(None, "application_id", APPLICATION_ID)
        .map_err(error)?;
    transaction
        .pragma_update(None, "user_version", 1)
        .map_err(error)?;
    let mut count = 0;
    for (table, rows) in object.iter().filter(|(name, _)| name.as_str() != "version") {
        if !identifier(table) {
            return Err(error(format!("invalid table name: {table}")));
        }
        let rows = rows
            .as_object()
            .ok_or_else(|| error(format!("{table}: expected a string map")))?;
        transaction.execute_batch(&format!(r#"CREATE TABLE "{table}" (key TEXT PRIMARY KEY, value TEXT NOT NULL, key_norm TEXT NOT NULL, value_norm TEXT NOT NULL);"#)).map_err(error)?;
        for column in ["key_norm", "value_norm"] {
            let mut index = format!("idx_{table}_{column}");
            while object.keys().any(|name| name.eq_ignore_ascii_case(&index)) {
                index.push('_');
            }
            transaction
                .execute_batch(&format!(
                    r#"CREATE INDEX "{index}" ON "{table}"({column});"#
                ))
                .map_err(error)?;
        }
        let mut insert = transaction
            .prepare(&format!(r#"INSERT INTO "{table}" VALUES (?1, ?2, ?3, ?4)"#))
            .map_err(error)?;
        for (key, value) in rows {
            let value = value
                .as_str()
                .ok_or_else(|| error(format!("{table}.{key}: expected a string")))?;
            if key.trim().is_empty() {
                continue;
            }
            insert
                .execute(params![key, value, normalize(key), normalize(value)])
                .map_err(error)?;
            count += 1;
        }
    }
    transaction.commit().map_err(error)?;
    connection.close().map_err(|(_, err)| error(err))?;
    temporary.as_file().sync_all().map_err(error)?;
    temporary.persist(target).map_err(error)?;
    Ok(count)
}

pub fn open_dictionary(
    path: String,
) -> Result<RustOpaque<crate::api::dictionary::Dictionary>, ParseError> {
    let connection =
        Connection::open_with_flags(path, OpenFlags::SQLITE_OPEN_READ_ONLY).map_err(error)?;
    let application_id: i64 = connection
        .pragma_query_value(None, "application_id", |row| row.get(0))
        .map_err(error)?;
    let version: i64 = connection
        .pragma_query_value(None, "user_version", |row| row.get(0))
        .map_err(error)?;
    if application_id != APPLICATION_ID || version != 1 {
        return Err(error("not an imported dictionary"));
    }
    let tables = connection
        .prepare("SELECT name FROM sqlite_schema WHERE type = 'table' AND substr(name, 1, 7) <> 'sqlite_'")
        .map_err(error)?
        .query_map([], |row| row.get::<_, String>(0))
        .map_err(error)?
        .collect::<Result<HashSet<_>, _>>()
        .map_err(error)?;
    let mut entry_count = 0;
    for table in &tables {
        if !identifier(table) {
            return Err(error("invalid dictionary table"));
        }
        // Validate required columns before accepting a saved file.
        connection
            .prepare(&format!(
                r#"SELECT key, value, key_norm, value_norm FROM "{table}" LIMIT 0"#
            ))
            .map_err(error)?;
        entry_count += connection
            .query_row(&format!(r#"SELECT count(*) FROM "{table}""#), [], |row| {
                row.get::<_, i64>(0)
            })
            .map_err(error)? as u64;
    }
    Ok(RustOpaque::new(Dictionary {
        connection: Arc::new(Mutex::new(connection)),
        tables: Arc::new(tables),
        entry_count,
    }))
}

pub fn dictionary_entry_count(dictionary: RustOpaque<crate::api::dictionary::Dictionary>) -> u64 {
    dictionary.entry_count()
}

#[derive(Debug)]
pub(crate) struct DictionaryHit {
    pub raw: String,
    pub display: String,
}

// Smallest Unicode string strictly above every string beginning with this prefix.
fn prefix_upper(text: &str) -> Option<String> {
    let mut chars: Vec<char> = text.chars().collect();
    while let Some(last) = chars.pop() {
        if let Some(next) = ((last as u32 + 1)..=0x10ffff).find_map(char::from_u32) {
            chars.push(next);
            return Some(chars.into_iter().collect());
        }
    }
    None
}

impl Dictionary {
    #[flutter_rust_bridge::frb(ignore)]
    pub(crate) fn lookup(&self, table: &str, key: &str) -> Result<Option<String>, String> {
        use rusqlite::OptionalExtension;
        if !identifier(table) || !self.tables.contains(table) {
            return Err("unknown dictionary table".into());
        }
        self.connection
            .lock()
            .map_err(|e| e.to_string())?
            .query_row(
                &format!(r#"SELECT value FROM "{table}" WHERE key=?1"#),
                [key],
                |r| r.get(0),
            )
            .optional()
            .map_err(|e| e.to_string())
    }

    #[flutter_rust_bridge::frb(ignore)]
    pub fn entry_count(&self) -> u64 {
        self.entry_count
    }

    #[flutter_rust_bridge::frb(ignore)]
    pub(crate) fn search(
        &self,
        table: &str,
        text: &str,
        field: &str,
        mode: &str,
        limit: usize,
    ) -> Result<Vec<DictionaryHit>, String> {
        if !identifier(table) || !self.tables.contains(table) {
            return Err(format!("unknown dictionary table: {table}"));
        }
        let columns: &[&str] = match field {
            "key" => &["key_norm"],
            "value" => &["value_norm"],
            "any" => &["key_norm", "value_norm"],
            _ => return Err("field must be key, value, or any".into()),
        };
        if !matches!(mode, "exact" | "prefix" | "contains") {
            return Err("mode must be exact, prefix, or contains".into());
        }
        let text = normalize(text);
        if text.is_empty() {
            return Ok(Vec::new());
        }
        let upper = prefix_upper(&text);
        let conditions = columns
            .iter()
            .map(|col| match mode {
                "exact" => format!("{col} = ?1"),
                "contains" => format!("instr({col}, ?1) > 0"),
                _ if upper.is_some() => format!("({col} >= ?1 AND {col} < ?2)"),
                _ => format!("{col} >= ?1"),
            })
            .collect::<Vec<_>>();
        let length = match field {
            "key" => "length(key_norm)".to_string(),
            "value" => "length(value_norm)".to_string(),
            // Sort the union by the shortest matching norm, ignoring unrelated columns.
            _ => format!(
                "min(CASE WHEN {} THEN length(key_norm) ELSE 9223372036854775807 END, CASE WHEN {} THEN length(value_norm) ELSE 9223372036854775807 END)",
                conditions[0], conditions[1],
            ),
        };
        let conditions = conditions.join(" OR ");
        // Only validated identifiers from the imported schema enter SQL; values remain bound.
        let sql = format!(
            r#"SELECT key, value FROM "{table}" WHERE {conditions} ORDER BY {length}, key LIMIT ?3"#
        );
        let connection = self.connection.lock().map_err(|err| err.to_string())?;
        let mut statement = connection.prepare(&sql).map_err(|err| err.to_string())?;
        let result = statement
            .query_map(params![text, upper, limit.clamp(1, 50) as i64], |row| {
                Ok(DictionaryHit {
                    raw: row.get(0)?,
                    display: row.get(1)?,
                })
            })
            .map_err(|err| err.to_string())?
            .collect::<Result<Vec<_>, _>>()
            .map_err(|err| err.to_string());
        result
    }
}
