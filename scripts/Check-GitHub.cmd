@echo off
setlocal
pushd "%~dp0.." || exit /b 1
set "GIT_TERMINAL_PROMPT=0"
if defined CODEX_PERMISSION_PROFILE echo Codex profile: %CODEX_PERMISSION_PROFILE%
if defined CODEX_SANDBOX_NETWORK_DISABLED echo Codex network disabled: %CODEX_SANDBOX_NETWORK_DISABLED%
git.exe --version
git.exe -c http.sslBackend=openssl -c credential.helper= -c http.lowSpeedLimit=1 -c http.lowSpeedTime=15 ls-remote --exit-code https://github.com/yuji-katori/RX-mtkernel_3.git HEAD
set "rc=%errorlevel%"
if "%rc%"=="0" echo GitHub HTTPS read OK.
popd
exit /b %rc%
