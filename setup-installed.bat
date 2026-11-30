@echo off
title Offline AI Chat - Setup (installed version)
set "APPDIR=%LOCALAPPDATA%\OfflineAI"

echo ================================================================
echo  Offline AI Chat - First-time setup (installed version)
echo ================================================================
echo.
echo This installed version stores everything in your own user folder:
echo   %APPDIR%
echo (not next to the installed .exe -- Program Files isn't writable
echo without admin rights, and an uninstall/reinstall would wipe it).
echo.

REM Same two-part check as the portable setup.bat: the .exe stub alone
REM existing does NOT mean a working engine is installed (recent llama.cpp
REM builds split it into a stub + llama-server-impl.dll).
if exist "%APPDIR%\engine\llama-server.exe" if exist "%APPDIR%\engine\llama-server-impl.dll" (
    echo [OK] Engine already present. Skipping engine download.
    goto CHECK_MODEL
)

if not exist "%APPDIR%\engine" mkdir "%APPDIR%\engine"

echo [1/2] Downloading the llama.cpp inference engine (Windows CPU build)...
echo        Source: https://github.com/ggml-org/llama.cpp/releases
echo        License: MIT ^(see https://github.com/ggml-org/llama.cpp/blob/master/LICENSE^)
echo.

powershell -NoProfile -ExecutionPolicy Bypass -Command ^
  "$ErrorActionPreference = 'Stop';" ^
  "try {" ^
  "  $releases = Invoke-RestMethod -Uri 'https://api.github.com/repos/ggml-org/llama.cpp/releases?per_page=10' -Headers @{ 'User-Agent' = 'offline-ai-chat-setup' };" ^
  "  $build = $releases | Where-Object { $_.tag_name -match '^b[0-9]+$' } | Select-Object -First 1;" ^
  "  if (-not $build) { throw 'Could not find a numbered llama.cpp build release.' };" ^
  "  $asset = $build.assets | Where-Object { $_.name -like '*-bin-win-cpu-x64.zip' } | Select-Object -First 1;" ^
  "  if (-not $asset) { throw 'Could not find a Windows CPU build asset in release ' + $build.tag_name };" ^
  "  Write-Host ('  Found build ' + $build.tag_name + ': ' + $asset.name);" ^
  "  $zipPath = Join-Path $env:TEMP 'llama-cpu-x64.zip';" ^
  "  Invoke-WebRequest -Uri $asset.browser_download_url -OutFile $zipPath -UseBasicParsing;" ^
  "  $extractDir = Join-Path $env:TEMP 'llama-cpu-x64-extracted';" ^
  "  if (Test-Path $extractDir) { Remove-Item $extractDir -Recurse -Force };" ^
  "  Expand-Archive -Path $zipPath -DestinationPath $extractDir -Force;" ^
  "  $files = Get-ChildItem -Path $extractDir -Recurse -Include '*.dll','llama-server.exe';" ^
  "  New-Item -ItemType Directory -Force -Path '%APPDIR%\engine' | Out-Null;" ^
  "  foreach ($f in $files) { Copy-Item $f.FullName -Destination '%APPDIR%\engine' -Force; Write-Host ('  Installed ' + $f.Name) };" ^
  "  Remove-Item $zipPath -Force -ErrorAction SilentlyContinue;" ^
  "  Remove-Item $extractDir -Recurse -Force -ErrorAction SilentlyContinue;" ^
  "  Write-Host '[OK] Engine installed.' -ForegroundColor Green;" ^
  "} catch {" ^
  "  Write-Host ('[ERROR] ' + $_.Exception.Message) -ForegroundColor Red;" ^
  "  Write-Host 'Download it manually from https://github.com/ggml-org/llama.cpp/releases';" ^
  "  Write-Host ('(grab the *-bin-win-cpu-x64.zip asset) and copy llama-server.exe + the DLLs into ' + '%APPDIR%\engine');" ^
  "  exit 1;" ^
  "}"

if %errorlevel% neq 0 (
    pause
    exit /b
)

:CHECK_MODEL
echo.
if exist "%APPDIR%\models\*.gguf" (
    echo [OK] A .gguf model is already present. Setup complete.
    goto DONE
)

if not exist "%APPDIR%\models" mkdir "%APPDIR%\models"

echo [2/2] No model found yet.
echo.
echo This project does not auto-download a model, since the right size/model
echo depends on your hardware and preference. Pick ONE of the following,
echo download the .gguf file, and place it in:
echo   %APPDIR%\models
echo.
echo   Very low RAM / 4GB  : Qwen2.5-0.5B-Instruct-GGUF        (~0.5 GB)
echo     https://huggingface.co/Qwen/Qwen2.5-0.5B-Instruct-GGUF
echo.
echo   Low-end / 8GB RAM   : Qwen2.5-Coder-1.5B-Instruct-GGUF  (~1 GB)
echo     https://huggingface.co/Qwen/Qwen2.5-Coder-1.5B-Instruct-GGUF
echo.
echo   Balanced / 16GB RAM : Qwen2.5-Coder-7B-Instruct-GGUF    (~4.5 GB, Q4_K_M)
echo     https://huggingface.co/Qwen/Qwen2.5-Coder-7B-Instruct-GGUF
echo.
echo   General chat        : Meta-Llama-3.1-8B-Instruct-GGUF   (~4.9 GB, Q4_K_M)
echo     https://huggingface.co/bartowski/Meta-Llama-3.1-8B-Instruct-GGUF
echo.
echo After downloading, re-run this script (or just launch Offline AI Chat --
echo it auto-picks whichever .gguf file it finds).
echo.
explorer "%APPDIR%\models"

:DONE
pause
