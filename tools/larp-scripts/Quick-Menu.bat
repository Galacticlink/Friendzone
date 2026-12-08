@echo off
setlocal EnableExtensions
title Quick menu rebuild (game can stay open)
rem Rebuilds only Kerosene.asi and swaps it in while the game runs: ViceHook loads plugins from a shadow copy, so the
rem file isn't locked, and "reload" in ViceConsole.run makes it load the new one. Log: D:\larp\logs\quick-menu.log
set "SRC=D:\ModMenu"
set "LARP=D:\larp"
set "KER=%SRC%\Kerosene"
set "VH=%LARP%\mods\vicehook"
if not exist "%LARP%\logs" mkdir "%LARP%\logs"
set "LOG=%LARP%\logs\quick-menu.log"
echo Quick menu build %DATE% %TIME%> "%LOG%"

set "VCVARS="
set "VSWHERE=%ProgramFiles(x86)%\Microsoft Visual Studio\Installer\vswhere.exe"
if not exist "%VSWHERE%" goto no_vswhere
setlocal EnableDelayedExpansion
for /f "usebackq delims=" %%I in (`""!VSWHERE!" -latest -products * -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath"`) do if exist "%%I\VC\Auxiliary\Build\vcvars64.bat" set "VCVARS=%%I\VC\Auxiliary\Build\vcvars64.bat"
endlocal & set "VCVARS=%VCVARS%"
:no_vswhere
if not defined VCVARS (echo Visual Studio C++ tools not found.>> "%LOG%" & goto fail)
call "%VCVARS%" >nul

set "VHB=%SRC%\vicehook\build-rel"
if not exist "%VHB%\ViceHook.lib" set "VHB=%SRC%\vicehook\build-rel\Release"
if not exist "%VHB%\ViceHook.lib" (echo ViceHook.lib not found: run Rebuild-ModMenu.bat once.>> "%LOG%" & goto fail)

echo Building Kerosene.asi...
if not exist "%KER%\build\quick" mkdir "%KER%\build\quick"
pushd "%KER%"
cl /nologo /std:c++17 /O2 /EHsc /MT /LD /utf-8 /W3 /D_CRT_SECURE_NO_WARNINGS /I"%KER%\sdk\vicehook\inc" /Isrc /Fobuild\quick\ src\*.cpp /link /LIBPATH:"%VHB%" ViceHook.lib user32.lib gdi32.lib /OUT:build\quick\Kerosene.asi >> "%LOG%" 2>&1
if errorlevel 1 ( popd & goto fail )
popd

copy /y "%KER%\build\quick\Kerosene.asi" "%VH%\Kerosene.asi" >> "%LOG%" 2>&1
if errorlevel 1 (echo Could not replace Kerosene.asi - is it locked?>> "%LOG%" & goto fail)
copy /y "%KER%\build\quick\Kerosene.asi" "%KER%\build\Kerosene.asi" >nul 2>&1
robocopy "%KER%\data" "%VH%\Kerosene" /E /XC /XN /XO /NFL /NDL /NJH /NJS /NP >nul
tasklist /fi "imagename eq larp.exe" | find /i "larp.exe" >nul
if errorlevel 1 (
    echo Installed. The game isn't running: it loads next start.
    echo QUICK OK, game not running>> "%LOG%"
    goto done
)
rem ViceHook runs this file's lines as console commands when it changes.
echo reload> "%VH%\ViceConsole.run"
echo Installed and reloaded in game.
echo QUICK OK (reloaded)>> "%LOG%"
goto done

:fail
powershell -NoProfile -Command "Get-Content -Tail 40 '%LOG%'"
echo.
echo QUICK BUILD FAILED (full log: %LOG%)
echo QUICK FAILED>> "%LOG%"
if /i not "%~1"=="nopause" pause
exit /b 1
:done
if /i not "%~1"=="nopause" timeout /t 4 >nul
exit /b 0
