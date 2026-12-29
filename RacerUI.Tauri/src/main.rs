// Prevents an extra console window on Windows in release builds.
#![cfg_attr(not(debug_assertions), windows_subsystem = "windows")]

use std::{
    io::{BufRead, BufReader, Write},
    net::TcpStream,
    path::{Path, PathBuf},
    process::{Child, Command},
    sync::Mutex,
    time::{Duration, Instant},
};
use tauri::{Manager, RunEvent, WebviewUrl, WebviewWindowBuilder};

const SERVER_URL: &str = "http://localhost:6500";
const SERVER_ADDR: &str = "127.0.0.1:6500";
const READY_TIMEOUT: Duration = Duration::from_secs(60);

/// Handle to the spawned RacerUI.exe server so it can be killed on exit.
struct ServerProcess(Mutex<Option<Child>>);

fn main() {
    tauri::Builder::default()
        .plugin(tauri_plugin_single_instance::init(|app, _args, _cwd| {
            // Second launch: focus the existing window and exit this instance.
            if let Some(window) = app.get_webview_window("main") {
                let _ = window.unminimize();
                let _ = window.set_focus();
            }
        }))
        .setup(|app| {
            let exe_dir = std::env::current_exe()
                .ok()
                .and_then(|p| p.parent().map(|d| d.to_path_buf()))
                .unwrap_or_default();
            let resource_dir = app.path().resource_dir()?;
            let server_exe = find_sidecar(&exe_dir, &resource_dir);
            let data_dir = data_dir();

            let mut ready = server_alive();
            if !ready && server_exe.exists() {
                std::fs::create_dir_all(&data_dir)?;
                let mut cmd = Command::new(&server_exe);
                cmd.current_dir(server_exe.parent().unwrap_or(&resource_dir))
                    .env("ASPNETCORE_ENVIRONMENT", "Production")
                    .env("ASPNETCORE_URLS", SERVER_URL)
                    .env("RACERUI_DATA_DIR", &data_dir);
                #[cfg(windows)]
                {
                    use std::os::windows::process::CommandExt;
                    // CREATE_NO_WINDOW - the server is console-subsystem and
                    // would otherwise pop up a console window.
                    cmd.creation_flags(0x08000000);
                }
                let child = cmd.spawn().map_err(|e| {
                    format!("failed to start {}: {e}", server_exe.display())
                })?;
                app.manage(ServerProcess(Mutex::new(Some(child))));

                ready = wait_for_server();
                if !ready {
                    eprintln!("RacerUI server did not respond on {SERVER_ADDR} within {READY_TIMEOUT:?}");
                }
            } else if !ready {
                eprintln!(
                    "sidecar not found at {} - assuming the server is already running",
                    server_exe.display()
                );
            }

            WebviewWindowBuilder::new(
                app,
                "main",
                WebviewUrl::External(SERVER_URL.parse().expect("valid url")),
            )
            .title("RacerUI")
            .fullscreen(true)
            .build()?;

            #[cfg(debug_assertions)]
            app.get_webview_window("main").unwrap().open_devtools();

            // If the sidecar dies (crash or the UI's Quit action), exit the
            // app so the window doesn't sit on a dead server.
            let handle = app.handle().clone();
            std::thread::spawn(move || loop {
                std::thread::sleep(Duration::from_secs(1));
                let dead = {
                    let state = handle.state::<ServerProcess>();
                    let mut guard = state.0.lock().unwrap();
                    match guard.as_mut() {
                        Some(child) => !matches!(child.try_wait(), Ok(None)),
                        None => break,
                    }
                };
                if dead {
                    handle.exit(0);
                    break;
                }
            });

            Ok(())
        })
        .build(tauri::generate_context!())
        .expect("error while building RacerUI")
        .run(|app, event| {
            if let RunEvent::Exit = event {
                if let Some(state) = app.try_state::<ServerProcess>() {
                    if let Some(mut child) = state.0.lock().unwrap().take() {
                        let _ = child.kill();
                        let _ = child.wait();
                    }
                }
            }
        });
}

/// externalBin sidecars are installed next to the app executable (the
/// resource dir on Windows). Also check the exe dir directly - in debug
/// builds the resource dir is cargo's target/debug, not the exe location.
fn find_sidecar(exe_dir: &Path, resource_dir: &Path) -> PathBuf {
    for dir in [exe_dir, resource_dir] {
        for name in ["RacerUIServer-x86_64-pc-windows-msvc.exe", "RacerUIServer.exe"] {
            let candidate = dir.join(name);
            if candidate.exists() {
                return candidate;
            }
        }
    }
    exe_dir.join("RacerUIServer.exe")
}

fn data_dir() -> PathBuf {
    match std::env::var_os("APPDATA") {
        Some(appdata) => PathBuf::from(appdata).join("RacerUI"),
        None => PathBuf::from(".").join("RacerUI"),
    }
}

/// Poll GET /healthz until the server answers 200 (or the timeout hits).
fn wait_for_server() -> bool {
    let deadline = Instant::now() + READY_TIMEOUT;
    while Instant::now() < deadline {
        if server_alive() {
            return true;
        }
        std::thread::sleep(Duration::from_millis(250));
    }
    false
}

/// One-shot check: is a server already answering healthz on 6500?
fn server_alive() -> bool {
    if let Ok(mut stream) = TcpStream::connect(SERVER_ADDR) {
        let _ = stream.set_read_timeout(Some(Duration::from_secs(2)));
        let _ = stream.set_write_timeout(Some(Duration::from_secs(2)));
        if stream
            .write_all(b"GET /healthz HTTP/1.1\r\nHost: localhost\r\nConnection: close\r\n\r\n")
            .is_ok()
        {
            let mut reader = BufReader::new(stream);
            let mut status = String::new();
            if reader.read_line(&mut status).is_ok() && status.contains(" 200") {
                return true;
            }
        }
    }
    false
}


