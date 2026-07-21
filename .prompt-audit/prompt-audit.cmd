@echo off
setlocal
for /f "delims=" %%R in ('git rev-parse --show-toplevel 2^>nul') do set "PROMPT_AUDIT_ROOT=%%R"
if not defined PROMPT_AUDIT_ROOT exit /b 0
set "PROMPT_AUDIT_ARCH=amd64"
if /I "%PROCESSOR_ARCHITECTURE%"=="ARM64" set "PROMPT_AUDIT_ARCH=arm64"
set "PROMPT_AUDIT_BINARY=%PROMPT_AUDIT_ROOT%\.prompt-audit\bin\windows\%PROMPT_AUDIT_ARCH%\prompt-audit.exe"
"%PROMPT_AUDIT_BINARY%" %*
if /I "%~1"=="capture" exit /b 0
if /I "%~1"=="reconcile" exit /b 0
exit /b %ERRORLEVEL%
