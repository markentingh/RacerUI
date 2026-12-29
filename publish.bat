@echo off
setlocal
cd /d "%~dp0"

set "MODE=%~1"
if "%MODE%"=="" set "MODE=release"
if /i not "%MODE%"=="release" if /i not "%MODE%"=="debug" (
  echo Usage: publish.bat [release^|debug]   ^(default: release^)
  exit /b 1
)

set "OUT=publish\%MODE%"
set "SRV=publish\_server"

echo [1/6] Building React client (RacerUI.Web.Client)...
pushd RacerUI.Web.Client
call npm install
if errorlevel 1 goto :failpop
if exist dist rmdir /s /q dist
call npm run build
if errorlevel 1 goto :failpop
popd

echo [2/6] Publishing RacerUI server (self-contained win-x64)...
if exist %SRV% rmdir /s /q %SRV%
dotnet publish RacerUI.Web.Server\RacerUI.csproj -c Release -r win-x64 --self-contained true -p:PublishSingleFile=true -p:IncludeNativeLibrariesForSelfExtract=true -p:EnableCompressionInSingleFile=true -o %SRV%
if errorlevel 1 goto :fail

echo [3/6] Staging app files into %OUT%...
if exist %OUT% rmdir /s /q %OUT%
mkdir %OUT%
copy /Y %SRV%\RacerUI.exe %OUT%\RacerUIServer.exe >nul
copy /Y %SRV%\appsettings*.json %OUT%\ >nul
xcopy /E /I /Y /Q RacerUI.Web.Client\dist %OUT%\client >nul
copy /Y RacerUI.Web.Server\config.prod.json %OUT%\ >nul
copy /Y RacerUI.SQL\RacerUI.sqlite %OUT%\ >nul

echo [4/6] Building updater (RacerUI.Setup) + version stamp...
cargo build --release --manifest-path RacerUI.Setup\Cargo.toml
if errorlevel 1 goto :fail
copy /Y RacerUI.Setup\target\release\setup.exe %OUT%\setup.exe >nul
copy /Y version.txt %OUT%\version.txt >nul

echo [5/6] Staging Tauri sidecar + resources...
if not exist RacerUI.Tauri\binaries mkdir RacerUI.Tauri\binaries
copy /Y %OUT%\RacerUIServer.exe RacerUI.Tauri\binaries\RacerUIServer-x86_64-pc-windows-msvc.exe >nul
if not exist RacerUI.Tauri\resources mkdir RacerUI.Tauri\resources
if exist RacerUI.Tauri\resources\client rmdir /s /q RacerUI.Tauri\resources\client
xcopy /E /I /Y /Q %OUT%\client RacerUI.Tauri\resources\client >nul
copy /Y %OUT%\config.prod.json RacerUI.Tauri\resources\ >nul
copy /Y %OUT%\RacerUI.sqlite RacerUI.Tauri\resources\ >nul

echo [6/6] Building Tauri shell (%MODE%)...
pushd RacerUI.Tauri
call npm install
if errorlevel 1 goto :failpop
if /i "%MODE%"=="debug" (
  call cargo build
  if errorlevel 1 goto :failpop
  copy /Y target\debug\RacerUI.exe ..\%OUT%\RacerUI.exe >nul
) else (
  call npx tauri build
  if errorlevel 1 goto :failpop
  copy /Y target\release\RacerUI.exe ..\%OUT%\RacerUI.exe >nul
  if exist ..\%OUT%\bundle rmdir /s /q ..\%OUT%\bundle
  xcopy /E /I /Y /Q target\release\bundle ..\%OUT%\bundle >nul
)
popd

if /i "%MODE%"=="release" (
  set /p APPVER=<version.txt
  if exist publish\RacerUI-%APPVER%.zip del publish\RacerUI-%APPVER%.zip
  powershell -NoProfile -Command "Get-ChildItem -Path '%OUT%' | Where-Object { $_.Name -ne 'bundle' } | Compress-Archive -DestinationPath 'publish\RacerUI-%APPVER%.zip' -Force"
  if errorlevel 1 goto :fail
)

echo.
echo Done.
echo   App:     %OUT%\RacerUI.exe
if /i "%MODE%"=="release" echo   Bundles: %OUT%\bundle\
if /i "%MODE%"=="release" echo   Update:  publish\RacerUI-%APPVER%.zip
goto :eof

:failpop
popd
:fail
echo.
echo BUILD FAILED
exit /b 1
