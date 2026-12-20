use super::*;
use std::{
    thread,
    time::{Duration, Instant},
};

fn engine(code: &str, control: Arc<Control>) -> boa::Boa {
    boa::Boa::load("probe", code, "", Limits::default(), control)
        .unwrap()
        .0
}
#[test]
fn fifo_rejection_and_recovery() {
    let mut e = engine(
        r#"(()=>{let order='';
 return cmd=>{
 if(cmd==='verify'){if(order!=='abc')throw Error(order);return;}
 Promise.resolve().then(()=>{order+='a';Promise.resolve().then(()=>order+='c')});
 Promise.resolve().then(()=>order+='b');
 let p=Promise.reject('caught');Promise.resolve().then(()=>p.catch(()=>{}));
 Promise.reject('orphan');
 }})()"#,
        Arc::default(),
    );
    e.call("begin").unwrap();
    let errors = e.drain().unwrap();
    assert_eq!(errors.len(), 1);
    assert!(errors[0].contains("orphan"));
    e.call("verify").unwrap();
    assert_eq!(e.pending(), 0);
}

#[test]
fn generation_and_cleanup() {
    let mut runtime = SiteRuntime::new(
        "cmd=>__native(JSON.stringify({type:'reply',runtimeId:__session}))".into(),
        "".into(),
        HashMap::new(),
        Arc::default(),
    );
    runtime.dispatch(json!({"type":"start"}));
    let old = runtime.id.clone();
    runtime.dispatch(json!({"type":"reset","runtimeId":old}));
    assert_ne!(old, runtime.id);
    runtime.control.interrupt(old.parse().unwrap());
    assert!(!runtime.control.interrupted());
    let out = runtime.dispatch(json!({"type":"respond","runtimeId":old}));
    assert_eq!(
        serde_json::from_slice::<Value>(&out[0]).unwrap()["reason"],
        "generation"
    );
    runtime.clear();
    assert!(runtime.engine.is_none());
    assert_eq!(LOCAL.with_borrow(Host::counts), (0, 0));
}

fn rss() -> u64 {
    let out = std::process::Command::new("ps")
        .args(["-o", "rss=", "-p", &std::process::id().to_string()])
        .output()
        .unwrap();
    String::from_utf8(out.stdout)
        .unwrap()
        .trim()
        .parse::<u64>()
        .unwrap()
        * 1024
}

// tools/pressure.mjs launches one copy of the test binary per probe with a
// parent deadline and RSS monitor. Ordinary cargo test only checks the defaults.
#[test]
fn isolated_probe() {
    let Ok(name) = std::env::var("CATWEB_PROBE") else {
        let l = Limits::default();
        assert_eq!(
            (l.loops, l.recursion, l.stack, l.jobs),
            (1_000_000, 256, 10_240, 16_384)
        );
        return;
    };
    let control = Arc::new(Control::default());
    control.generation.store(1, Ordering::Release);
    let mut samples = vec![rss()];
    let body = match name.as_str() {
        "loop" => "try{while(true){}}catch(e){throw Error('caught')}",
        "nested" => "for(let i=0;i<2;i++){for(let j=0;j<1200000;j++){} }",
        "recursion" => "function f(){return f()} f()",
        "mutual" => "function f(){return g()}function g(){return f()} f()",
        "stack" => "function f(){return f(...Array(128).fill(1))} f()",
        "promise" => "Promise.resolve().then(()=>{while(true){}})",
        "chain" | "close" | "cancel" => "function f(){Promise.resolve().then(f)} f()",
        "sync" => "function f(n){return n<2?n:f(n-1)+f(n-2)} f(22)",
        "dom" => {
            r#"const html='<html><body>'+'<div class="probe">x</div>'.repeat(20000)+'</body></html>';
 const id=JSON.parse(__native(JSON.stringify(['parse',1,html,'https://fixture.invalid'])));
 const token=__native(id);
 const rows=JSON.parse(__native(JSON.stringify(['css',id,0,'.probe']),token));
 if(rows.length!==20000)throw Error('query');"#
        }
        "memory" => {
            "if(n==='drop'){globalThis.arr=[];return;} (globalThis.arr??=[]).push(Array.from({length: +n},(_,i)=>({i,s:'item-'+i})));"
        }
        _ => panic!("unknown probe"),
    };
    let mut e = engine(&format!("n=>{{{body}}}"), control.clone());
    let start = Instant::now();
    let signal = matches!(name.as_str(), "sync" | "dom" | "close" | "cancel").then(|| {
        let ctl = control.clone();
        let cancel = name == "cancel";
        thread::spawn(move || {
            thread::sleep(Duration::from_millis(2));
            if cancel {
                ctl.interrupt(1)
            } else {
                ctl.close()
            }
            start.elapsed().as_micros()
        })
    });
    let outcome = if name == "memory" {
        for n in ["2000", "8000", "32000"] {
            e.call(n).unwrap();
            e.drain().unwrap();
            samples.push(rss());
        }
        e.call("drop").unwrap();
        e.collect();
        Ok(())
    } else {
        e.call("run").and_then(|_| e.drain().map(|_| ()))
    };
    let elapsed = start.elapsed().as_micros();
    let signal_us = signal.map(|s| s.join().unwrap());
    let error = outcome.err();
    samples.push(rss());
    let counts = LOCAL.with_borrow(Host::counts);
    drop(e);
    LOCAL.with_borrow_mut(|h| *h = Host::default());
    let mut fresh = engine("x=>{if(x!=='ok')throw Error('reset')}", Arc::default());
    fresh.call("ok").unwrap();
    fresh.drain().unwrap();
    println!(
        "PROBE {}",
        json!({"name":name,"elapsedUs":elapsed,"signalUs":signal_us,"error":error,"rss":samples,"documents":counts.0,"nodes":counts.1,"recovered":true})
    );
}
