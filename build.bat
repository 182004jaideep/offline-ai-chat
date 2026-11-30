@echo off
title Offline AI Chat - Build
cd /d "%~dp0"

echo ================================================================
echo  Offline AI Chat - Build helper
echo ================================================================
echo.
echo This checks for the two tools needed to BUILD this app from source
echo (Rust and Node.js) -- NOT needed to just run the already-built app,
echo these are only for compiling it yourself. Installs whichever is
echo missing via winget, then builds it.
echo.

set NEEDS_RESTART=0

where cargo >nul 2>nul
if errorlevel 1 (
    echo [1/2] Rust not found. Installing via winget...
    where winget >nul 2>nul
    if errorlevel 1 (
        echo [ERROR] winget isn't available on this machine.
        echo Install Rust manually from https://rustup.rs/ and re-run this script.
        pause
        exit /b 1
    )
    winget install --id Rustlang.Rustup -e --accept-source-agreements --accept-package-agreements
    if errorlevel 1 (
        echo [ERROR] Rust installation failed. Install it manually from https://rustup.rs/
        pause
        exit /b 1
    )
    echo [OK] Rust installed.
    set NEEDS_RESTART=1
) else (
    echo [OK] Rust already installed.
)

where node >nul 2>nul
if errorlevel 1 (
    echo [2/2] Node.js not found. Installing via winget...
    where winget >nul 2>nul
    if errorlevel 1 (
        echo [ERROR] winget isn't available on this machine.
        echo Install Node.js manually from https://nodejs.org/ and re-run this script.
        pause
        exit /b 1
    )
    winget install --id OpenJS.NodeJS.LTS -e --accept-source-agreements --accept-package-agreements
    if errorlevel 1 (
        echo [ERROR] Node.js installation failed. Install it manually from https://nodejs.org/
        pause
        exit /b 1
    )
    echo [OK] Node.js installed.
    set NEEDS_RESTART=1
) else (
    echo [OK] Node.js already installed.
)

if "%NEEDS_RESTART%"=="1" (
    echo.
    echo ================================================================
    echo  One or more tools were just installed. Windows needs a fresh
    echo  terminal to see them on PATH -- close this window, open a new
    echo  one, and run build.bat again to continue.
    echo ================================================================
    pause
    exit /b 0
)

echo.
echo Building the app -- this takes a few minutes the first time...
echo.
cd app
call npm install
if errorlevel 1 (
    echo [ERROR] npm install failed -- see the output above.
    pause
    exit /b 1
)
call npm run tauri build
if errorlevel 1 (
    echo [ERROR] Build failed -- see the output above.
    pause
    exit /b 1
)

echo.
echo [OK] Build complete.
echo.
echo Next: run the installer at
echo   app\src-tauri\target\release\bundle\nsis\Offline AI_0.1.0_x64-setup.exe
echo (or the .msi next to it), then run setup-installed.bat once to fetch
echo the engine.
pause
