//! RacerUI updater. Copies a downloaded payload over the installed app
//! folder, then restarts RacerUI.exe.
//!
//! Usage: setup.exe [payloadDir] [installDir] [exeToRestart]
//!   payloadDir    defaults to setup.exe's own directory (the temp folder)
//!   installDir    defaults to config.prod.json's InstallDir property
//!   exeToRestart  defaults to installDir\RacerUI.exe

use std::{
    env, fs,
    path::{Path, PathBuf},
    process::Command,
    thread::sleep,
    time::{Duration, Instant},
};

fn main() {
    let args: Vec<String> = env::args().collect();
    let payload_dir = args.get(1).map(PathBuf::from).unwrap_or_else(|| {
        env::current_exe()
            .ok()
            .and_then(|p| p.parent().map(|d| d.to_path_buf()))
            .unwrap_or_default()
    });
    let install_dir = args
        .get(2)
        .map(PathBuf::from)
        .filter(|p| !p.as_os_str().is_empty())
        .or_else(read_install_dir);
    let exe_to_restart = args
        .get(3)
        .map(PathBuf::from)
        .or_else(|| install_dir.as_ref().map(|d| d.join("RacerUI.exe")));

    println!("Updating RacerUI\n");

    let Some(install_dir) = install_dir else {
        eprintln!("Could not determine where RacerUI is installed.");
        std::process::exit(1);
    };

    println!("Waiting for RacerUI to close...");
    wait_for_exit(&["RacerUI.exe", "RacerUIServer.exe"]);

    let mut files = Vec::new();
    collect(&payload_dir, &mut files);
    files.retain(|f| {
        let name = f.file_name().and_then(|n| n.to_str()).unwrap_or("");
        !name.eq_ignore_ascii_case("setup.exe") && !name.eq_ignore_ascii_case("RacerUI.sqlite")
    });

    fs::create_dir_all(&install_dir).expect("create install dir");
    for (i, file) in files.iter().enumerate() {
        let rel = file.strip_prefix(&payload_dir).unwrap();
        let dest = install_dir.join(rel);
        fs::create_dir_all(dest.parent().unwrap()).expect("create subdir");
        copy_with_retry(file, &dest);
        progress(i + 1, files.len(), &rel.to_string_lossy());
    }

    // Seed the live database only when the data dir doesn't have one.
    let db_dir = PathBuf::from(env::var_os("APPDATA").unwrap_or_default()).join("RacerUI");
    let db = db_dir.join("RacerUI.sqlite");
    let seed = payload_dir.join("RacerUI.sqlite");
    if !db.exists() && seed.exists() {
        fs::create_dir_all(&db_dir).expect("create data dir");
        fs::copy(&seed, &db).expect("seed database");
    }

    println!("\n\nRestarting RacerUI...");
    if let Some(exe) = exe_to_restart.filter(|e| e.exists()) {
        let _ = Command::new(&exe)
            .current_dir(exe.parent().unwrap_or(Path::new(".")))
            .spawn();
    }
    sleep(Duration::from_millis(800));
}

/// Poll tasklist until no process with any of the names is running
/// (RacerUI shell + sidecar shutting down).
fn wait_for_exit(names: &[&str]) {
    let deadline = Instant::now() + Duration::from_secs(30);
    while Instant::now() < deadline {
        let running = names.iter().any(|name| {
            Command::new("tasklist")
                .args(["/FI", &format!("IMAGENAME eq {name}"), "/NH", "/FO", "CSV"])
                .output()
                .map(|o| String::from_utf8_lossy(&o.stdout).contains(&format!("\"{name}\"")))
                .unwrap_or(false)
        });
        if !running {
            return;
        }
        sleep(Duration::from_millis(250));
    }
}

fn collect(dir: &Path, out: &mut Vec<PathBuf>) {
    for entry in fs::read_dir(dir).expect("read payload dir").flatten() {
        let path = entry.path();
        if path.is_dir() {
            collect(&path, out);
        } else {
            out.push(path);
        }
    }
}

fn copy_with_retry(src: &Path, dest: &Path) {
    for attempt in 0..20 {
        match fs::copy(src, dest) {
            Ok(_) => return,
            Err(_) if attempt < 19 => sleep(Duration::from_millis(250)),
            Err(e) => panic!("copy {}: {e}", src.display()),
        }
    }
}

fn progress(done: usize, total: usize, name: &str) {
    let width = 30;
    let filled = done * width / total.max(1);
    let bar: String = "#".repeat(filled) + &"-".repeat(width - filled);
    let short: String = name.chars().take(40).collect();
    print!("\r[{bar}] {:>3}%  {short:40}", done * 100 / total.max(1));
    use std::io::Write;
    let _ = std::io::stdout().flush();
}

/// config.prod.json -> InstallDir (naive scan - the file is flat JSON
/// written by the server, no nested InstallDir keys).
fn read_install_dir() -> Option<PathBuf> {
    let text = fs::read_to_string(
        PathBuf::from(env::var_os("APPDATA")?)
            .join("RacerUI")
            .join("config.prod.json"),
    )
    .ok()?;
    let key = text.find("\"InstallDir\"")?;
    let colon = text[key..].find(':')? + key;
    let open = text[colon..].find('"')? + colon + 1;
    let close = text[open..].find('"')? + open;
    let dir = text[open..close].replace("\\\\", "\\");
    (!dir.is_empty()).then(|| PathBuf::from(dir))
}
