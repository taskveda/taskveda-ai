@echo off
rem TaskVeda AI launcher (Windows) - isolated replica built on a proven MIT-licensed coding engine.
rem Override the home base with TASKVEDA_AI_HOME if you installed TaskVeda AI somewhere else.
setlocal
set "TASKVEDA_AI_VERSION=0.1.1"
if not defined TASKVEDA_AI_HOME set "TASKVEDA_AI_HOME=%USERPROFILE%\taskveda-ai"
set "XDG_CONFIG_HOME=%TASKVEDA_AI_HOME%\config-home"
set "XDG_DATA_HOME=%TASKVEDA_AI_HOME%\data-home"
set "XDG_CACHE_HOME=%TASKVEDA_AI_HOME%\cache-home"
set OPENAI_API_KEY=
set ANTHROPIC_API_KEY=

if "%~1"=="--version" goto :version
if "%~1"=="-v" goto :version
if "%~1"=="version" goto :version
if "%~1"=="update" goto :update
if "%~1"=="mcp" goto :mcp
if exist "%USERPROFILE%\.opencode\bin\opencode.exe" goto :run_exe
where opencode >nul 2>&1 && goto :run_path
echo TaskVeda AI engine not found. Fix: re-run the TaskVeda AI installer (install.ps1) 1>&2
echo or install the engine manually, then try again. 1>&2
exit /b 1

:run_exe
"%USERPROFILE%\.opencode\bin\opencode.exe" --standalone %*
exit /b %ERRORLEVEL%

:run_path
opencode --standalone %*
exit /b %ERRORLEVEL%

:mcp
if exist "%USERPROFILE%\.opencode\bin\opencode.exe" goto :mcp_exe
where opencode >nul 2>&1 && goto :mcp_path
echo TaskVeda AI engine not found. Fix: re-run the TaskVeda AI installer (install.ps1) 1>&2
echo or install the engine manually, then try again. 1>&2
exit /b 1

:mcp_exe
"%USERPROFILE%\.opencode\bin\opencode.exe" %*
exit /b %ERRORLEVEL%

:mcp_path
opencode %*
exit /b %ERRORLEVEL%

:update
shift
if exist "%USERPROFILE%\.opencode\bin\opencode.exe" goto :update_exe
where opencode >nul 2>&1 && goto :update_path
echo TaskVeda AI engine not found. Fix: re-run the TaskVeda AI installer (install.ps1) 1>&2
exit /b 1

:update_exe
"%USERPROFILE%\.opencode\bin\opencode.exe" upgrade %*
exit /b %ERRORLEVEL%

:update_path
opencode upgrade %*
exit /b %ERRORLEVEL%

:version
echo TaskVeda AI v%TASKVEDA_AI_VERSION%
if exist "%USERPROFILE%\.opencode\bin\opencode.exe" (
  for /f "delims=" %%V in ('"%USERPROFILE%\.opencode\bin\opencode.exe" --version 2^>nul') do echo Engine: %%V
) else (
  where opencode >nul 2>&1 && for /f "delims=" %%V in ('opencode --version 2^>nul') do echo Engine: %%V
)
echo Powered by OpenCode (MIT) · https://www.taskveda.in
exit /b 0
