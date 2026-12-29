# RacerUI
#### A native desktop app for managing your racing simulator game library
Import your racing simulator game libraries and customize your gaming experience using a single-page React UI hosted by an embedded web server inside a native Tauri shell.

![Racer UI logo](https://raw.githubusercontent.com/markentingh/RacerUI/refs/heads/main/Images/Logo/RacerUI_Logo_Light_640x244.png)

### Installation
1. Run `publish.bat release` from the repo root — builds the React client, publishes the self-contained server, and bundles the Tauri shell + installers.
2. Run `publish\release\RacerUI.exe` (portable) or install via `publish\release\bundle\` (MSI / NSIS).
3. On first launch, `config.prod.json` and `RacerUI.sqlite` are seeded into `%APPDATA%\RacerUI`. Log in, then add your game to the library to start scanning for cars & tracks.

For a faster dev-iteration build, run `publish.bat debug` — output lands in `publish\debug\` with a debuggable shell (DevTools enabled).

### Docker Setup
1. Build the Docker image using the provided Dockerfile in `RacerUI.Web.Server`

### Configuration
* Configuration found in `RacerUI.Web.Server/config.prod.json` (seeded to `%APPDATA%\RacerUI` on first run)
    * `Admin` section contains admin username & password
* If you want to change the web server port, update `RacerUI.Web.Server/Properties/launchSettings.json` **RacerUI** profile

### Architecture
* `RacerUI.Web.Server` — ASP.NET Core 8 web server (`Program.cs`)
    * Models found in `RacerUI.Web.Server/Models`
    * Entities found in `RacerUI.Web.Server/Entities`
    * Controllers found in `RacerUI.Web.Server/Controllers` (REST API at `api/*`)
    * Serves the built React SPA from a `client/` folder next to the exe
* `RacerUI.Web.Client` — React 19 + Vite single-page app (`npm run build` → `dist/`)
* `RacerUI.Tauri` — Tauri v2 native shell (Rust); spawns `RacerUIServer.exe` as a sidecar, waits for `/healthz`, opens a fullscreen WebView2 window at `http://localhost:6500`
* `RacerUI.SQL` — SQLite database schema (`db.sql`) + seed database (`RacerUI.sqlite`)
* Uses **SignalR** for real-time updates between web app & server in `RacerUI.Web.Server/SignalR`
* Uses **SQLite + Dapper** for free database storage (repositories in `RacerUI.Web.Server/Repositories`)

### Icons
The SVG icons compiler can be found in `Images/SVG`. All SVG files located in `Images/SVG/icons` are compiled into `RacerUI.Web.Client/public/images/icons.svg`. Please follow the instructions below to compile icons

* run `gulp icons` to compile icons
* make sure no SVG elements contain `fill` attributes unless specified since we are going to use CSS colors to color the icons the same way we color text
