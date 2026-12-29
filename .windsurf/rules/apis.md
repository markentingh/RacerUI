---
trigger: always_on
---

# SQLite + Dapper Data Access Layer

* repositories belong in RacerUI.Web.Server/Repositories
* entities belong in RacerUI.Web.Server/Entities
* repositories must use entities for user input and/or method return objects

# Database structure
* located in /RacerUI.SQL/db.sql
* seed database file is RacerUI.SQL/RacerUI.sqlite; at runtime the server uses %APPDATA%/RacerUI/RacerUI.sqlite (seeded on first run if missing)

# SignalR Hubs
* located in /RacerUI.Web.Server/SignalR folder, DashboardHub.cs is used for analyzing new cars from the user's game content folder (for Assetto Corsa) and saving them to the database with AI generated meta data

# Client-side Framework
* React 19 + Vite SPA located in RacerUI.Web.Client; pages live in src/app/{page}/page.jsx, routing in src/routes, API calls in src/api
* build with `npm run build` in RacerUI.Web.Client (outputs dist/); dev server via `npm run dev`

# Cars page
* displays a list of cars via POST api/cars/filter from RacerUI.Web.Client/src/app/cars

# Tracks page
* displays a list of tracks via api/tracks endpoints from RacerUI.Web.Client/src/app/tracks
