# RacerUI
#### A native desktop app for managing your racing simulator game library
Import your racing simulator game libraries and customize your gaming experience using a single-page React UI hosted by an embedded web server inside a native Tauri shell.

![RacerUI dashboard](Images/screenshots/Screenshot%202026-12-29%20173303.jpg)
> ABOVE: Pick the vehicle you want to race with, filter by country, manufacturer, model, year, class, type, style, & specialization.

![RacerUI cars page](Images/screenshots/Screenshot%202026-12-29%20173322.jpg)
> ABOVE: View details about your selected vehicle, including biography, specifications, and performance data.

![RacerUI car details](Images/screenshots/Screenshot%202026-12-29%20173335.jpg)
> ABOVE: Configure your racing environment with the time of day, weather, racing rules, and AI vehicles to race with.

### Installation
1. Download the latest release from the [releases page](https://github.com/markentingh/RacerUI/releases) (`RacerUI-<version>.zip`) and extract it anywhere you like.
2. Run `RacerUI.exe` — the embedded web server starts and the app opens fullscreen.
3. On first launch, `config.prod.json` and `RacerUI.sqlite` are seeded into `%APPDATA%\RacerUI`. Log in (default `admin` / `123456`, change it in `config.prod.json`), then add your game to the library to start scanning for cars & tracks.

The app updates itself on launch — when a newer GitHub release exists it downloads it, closes, shows a progress bar while `setup.exe` installs it, and relaunches automatically.

### Development Setup
1. Bump `version.txt` (repo root) to the version being released.
2. Run `publish.bat release` from the repo root — builds the React client, publishes the self-contained server, compiles the Rust updater (`setup.exe`), bundles the Tauri shell + installers, and produces the update package `publish\RacerUI-<version>.zip`.
3. Run `publish\release\RacerUI.exe` (portable) or install via `publish\release\bundle\` (MSI / NSIS).
4. On first launch, `config.prod.json` and `RacerUI.sqlite` are seeded into `%APPDATA%\RacerUI`. Log in, then add your game to the library to start scanning for cars & tracks.

For a faster dev-iteration build, run `publish.bat debug` — output lands in `publish\debug\` with a debuggable shell (DevTools enabled).

### Auto Updates
The app self-updates on launch:

1. On startup the React app calls `GET /api/update/check`; the server compares the latest GitHub release against `version.txt` and downloads + extracts the `RacerUI-<version>.zip` asset into `%TEMP%\racerui-update-<tag>` when a newer one exists.
2. While the check runs, the app shows a "Checking for new version..." modal.
3. When an update is ready the server starts `setup.exe` from the extracted payload and React calls `/api/quit`; the server exits and the Tauri shell closes with it.
4. `RacerUI.Setup` (a ~240 KB Rust binary) waits for the app to exit, shows a console progress bar while copying the payload over the install dir (skipping `setup.exe` and `RacerUI.sqlite` — the DB is seeded into `%APPDATA%\RacerUI` only when missing), then relaunches `RacerUI.exe`.
5. The server stamps `Version` + `InstallDir` into `config.prod.json` on every start, which is how setup finds the install folder.

To publish an update: bump `version.txt`, run `publish.bat release`, create a GitHub release tagged with that version, and attach `publish\RacerUI-<version>.zip` as the release asset.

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
* `RacerUI.Tauri` — Tauri v2 native shell (Rust); single-instance, spawns `RacerUIServer.exe` as a sidecar, waits for `/healthz`, opens a fullscreen WebView2 window at `http://localhost:6500`; debug builds auto-open DevTools
* `RacerUI.Setup` — Rust updater binary (`cargo build --release` → `setup.exe`); runs from the temp payload dir, copies new files over the install dir with a progress bar, restarts the app
* `RacerUI.SQL` — SQLite database schema (`db.sql`) + seed database (`RacerUI.sqlite`)
* Uses **SignalR** for real-time updates between web app & server in `RacerUI.Web.Server/SignalR`
* Uses **SQLite + Dapper** for free database storage (repositories in `RacerUI.Web.Server/Repositories`)

### Icons
The SVG icons compiler can be found in `Images/SVG`. All SVG files located in `Images/SVG/icons` are compiled into `RacerUI.Web.Client/public/images/icons.svg`. Please follow the instructions below to compile icons

* run `gulp icons` to compile icons
* make sure no SVG elements contain `fill` attributes unless specified since we are going to use CSS colors to color the icons the same way we color text
