@echo off
setlocal enabledelayedexpansion

cd /d "%~dp0"
set "ROOT=%CD%"

set "TOOLS_DIR=%ROOT%\.tools"
set "FLUTTER_DIR=%TOOLS_DIR%\flutter"
set "FLUTTER_BIN=%FLUTTER_DIR%\bin\flutter.bat"

echo [setup] Root: %ROOT%

if not exist "%TOOLS_DIR%" (
  mkdir "%TOOLS_DIR%"
)

if not exist "%FLUTTER_BIN%" (
  echo [setup] Flutter not found, downloading stable SDK...

  powershell -NoProfile -ExecutionPolicy Bypass -Command ^
    "$ErrorActionPreference='Stop';" ^
    "$toolsDir = '%TOOLS_DIR%';" ^
    "New-Item -Force -ItemType Directory $toolsDir | Out-Null;" ^
    "$releases = Invoke-RestMethod 'https://storage.googleapis.com/flutter_infra_release/releases/releases_windows.json';" ^
    "$stableHash = $releases.current_release.stable;" ^
    "$release = $releases.releases | Where-Object { $_.hash -eq $stableHash } | Select-Object -First 1;" ^
    "if (-not $release) { throw 'Stable release not found' };" ^
    "$archiveUrl = 'https://storage.googleapis.com/flutter_infra_release/releases/' + $release.archive;" ^
    "$zipPath = Join-Path $toolsDir ('flutter-' + (Get-Date -Format 'yyyyMMddHHmmss') + '.zip');" ^
    "try { Start-BitsTransfer -Source $archiveUrl -Destination $zipPath } catch { Invoke-WebRequest $archiveUrl -OutFile $zipPath }" ^
    "Expand-Archive $zipPath -DestinationPath $toolsDir -Force;"

  if errorlevel 1 (
    echo [setup] Flutter download failed.
    exit /b 1
  )
)

echo [setup] Flutter: %FLUTTER_BIN%

if not exist "%ROOT%\server\.env" if exist "%ROOT%\server\.env.example" (
  copy "%ROOT%\server\.env.example" "%ROOT%\server\.env" >nul
)

echo [setup] Fetching Flutter packages...
pushd "%ROOT%\app"
call "%FLUTTER_BIN%" pub get
if errorlevel 1 (
  popd
  echo [setup] flutter pub get failed.
  exit /b 1
)
popd

where cargo >nul 2>nul
if errorlevel 1 (
  echo [setup] Rust toolchain not found: cargo
  echo [setup] Install Rust: https://rustup.rs/
  exit /b 1
)

echo [setup] Checking Rust backend deps...
pushd "%ROOT%\server"
cargo check
if errorlevel 1 (
  popd
  echo [setup] cargo check failed.
  exit /b 1
)
popd

echo [setup] Done.
echo [setup] Tip: if you want LLM chat to work, set LLM_BASE_URL / LLM_API_KEY in server\.env

