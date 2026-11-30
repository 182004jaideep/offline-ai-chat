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
echo missing via winget, then builds it -- all in this one run, no need
echo to reopen a terminal yourself.
echo.

set INSTALLED_SOMETHING=0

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
    set INSTALLED_SOMETHING=1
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
    set INSTALLED_SOMETHING=1
) else (
    echo [OK] Node.js already installed.
)

if "%INSTALLED_SOMETHING%"=="1" (
    echo.
    echo Refreshing PATH so this same window can see what was just installed...
    call :refresh_path

    where cargo >nul 2>nul
    if errorlevel 1 goto :need_restart
    where node >nul 2>nul
    if errorlevel 1 goto :need_restart

    echo [OK] PATH refreshed -- continuing in this same window, no restart needed.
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
exit /b 0

:need_restart
echo.
echo ================================================================
echo  Installed something, but this window still can't see it even
echo  after refreshing PATH. Close this window, open a brand-new
echo  terminal, and run build.bat again to continue -- don't type or
echo  paste any other commands, build.bat handles everything.
echo ================================================================
pause
exit /b 0

:refresh_path
REM Re-reads the System and User PATH straight from the registry and
REM applies them to THIS script's own process, so a just-installed tool
REM becomes usable immediately -- without this, Windows only applies a
REM PATH change to terminals opened after the install, which is exactly
REM what tripped up real users (they dismissed the "restart" message and
REM kept typing commands in the same window instead).
REM Uses reg.exe's absolute path (not just "reg") so this doesn't depend
REM on PATH already being correct to even run the command that fixes PATH.
set "SYS_PATH="
set "USER_PATH="
for /f "tokens=2,*" %%A in ('%SystemRoot%\System32\reg.exe query "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Environment" /v Path 2^>nul') do set "SYS_PATH=%%B"
for /f "tokens=2,*" %%A in ('%SystemRoot%\System32\reg.exe query "HKCU\Environment" /v Path 2^>nul') do set "USER_PATH=%%B"
REM Registry values are REG_EXPAND_SZ and may contain literal placeholders
REM like %SystemRoot% -- "call set" forces a second expansion pass so
REM those actually resolve, instead of ending up as broken literal text.
call set "SYS_PATH=%SYS_PATH%"
call set "USER_PATH=%USER_PATH%"
set "PATH=%SYS_PATH%;%USER_PATH%;%USERPROFILE%\.cargo\bin"
goto :eof
