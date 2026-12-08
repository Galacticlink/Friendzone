@echo off
setlocal
title Check larp compiles (game can stay open)
cd /d "%~dp0"
rem Type-checks larp without building larp.exe, so it works while the game runs. Log: logs\larp-check.log
if not exist "logs" mkdir "logs"
echo Checking larp... (log: D:\larp\logs\larp-check.log)
"%USERPROFILE%\.cargo\bin\cargo.exe" +stable check --release -p larp > "logs\larp-check.log" 2>&1
if errorlevel 1 (
    echo CHECK FAILED>> "logs\larp-check.log"
    powershell -NoProfile -Command "Get-Content -Tail 40 logs\larp-check.log"
    echo.
    echo larp has errors - see above.
    if /i not "%~1"=="nopause" pause
    exit /b 1
)
echo CHECK OK>> "logs\larp-check.log"
echo larp compiles.
if /i not "%~1"=="nopause" timeout /t 4 >nul
