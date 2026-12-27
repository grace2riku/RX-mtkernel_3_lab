@echo off
setlocal
rem Resolve the real npm launcher explicitly so a missing install cannot recurse.
if not exist "%APPDATA%\npm\codex.cmd" (
    echo Codex CLI not found at "%APPDATA%\npm\codex.cmd". 1>&2
    exit /b 1
)
if defined CODEX_PERMISSION_PROFILE goto native
if /i "%~1"=="--version" goto native
if /i "%~1"=="-V" goto native
if /i "%~1"=="--help" goto native
if /i "%~1"=="-h" goto native
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File "%~dp0..\..\scripts\Start-Authenticated.ps1" %*
exit /b %errorlevel%
:native
"%APPDATA%\npm\codex.cmd" %*
