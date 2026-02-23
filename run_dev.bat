@echo off
setlocal enabledelayedexpansion

cd /d "%~dp0"
set "ROOT=%CD%"

set "FLUTTER_BIN=%ROOT%\.tools\flutter\bin\flutter.bat"

if not exist "%FLUTTER_BIN%" (
  echo [run] Flutter not found, running setup_env.bat...
  call "%ROOT%\setup_env.bat"
  if errorlevel 1 exit /b 1
)

if not exist "%ROOT%\server\.env" if exist "%ROOT%\server\.env.example" (
  copy "%ROOT%\server\.env.example" "%ROOT%\server\.env" >nul
)

where cargo >nul 2>nul
if errorlevel 1 (
  echo [run] Rust toolchain not found: cargo
  echo [run] Run setup_env.bat to validate environment.
  exit /b 1
)

echo [run] Starting server and app...
start "DietX Server" /D "%ROOT%\server" cmd /k cargo run
start "DietX App" /D "%ROOT%\app" cmd /k ""%FLUTTER_BIN%" run -d windows --dart-define=API_BASE_URL=http://localhost:3000/api"

echo [run] Done.
echo [run] Close the two opened windows to stop.
