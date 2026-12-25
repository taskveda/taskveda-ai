@echo off
rem TaskVeda AI launcher (Windows) - TaskVeda-branded coding agent, isolated setup.
rem Override the home base with TASKVEDA_AI_HOME if you installed TaskVeda AI elsewhere.
setlocal
set "TASKVEDA_AI_VERSION=0.2.13"
if not defined TASKVEDA_AI_HOME set "TASKVEDA_AI_HOME=%USERPROFILE%\taskveda-ai"
set "XDG_CONFIG_HOME=%TASKVEDA_AI_HOME%\config-home"
set "XDG_DATA_HOME=%TASKVEDA_AI_HOME%\data-home"
set "XDG_CACHE_HOME=%TASKVEDA_AI_HOME%\cache-home"
set OPENAI_API_KEY=
set ANTHROPIC_API_KEY=

set "TV_BINARY="
if exist "%TASKVEDA_AI_HOME%\bin\taskveda-ai.new.exe" set "TV_BINARY=%TASKVEDA_AI_HOME%\bin\taskveda-ai.new.exe"
if exist "%USERPROFILE%\.opencode\bin\taskveda-ai.new.exe" set "TV_BINARY=%USERPROFILE%\.opencode\bin\taskveda-ai.new.exe"
if exist "%TASKVEDA_AI_HOME%\bin\taskveda-ai.exe" set "TV_BINARY=%TASKVEDA_AI_HOME%\bin\taskveda-ai.exe"
if exist "%USERPROFILE%\.opencode\bin\taskveda-ai.exe" set "TV_BINARY=%USERPROFILE%\.opencode\bin\taskveda-ai.exe"
set "BRANDED=0"
if defined TV_BINARY set "BRANDED=1"

rem Silent auto-update BEFORE the license gate: run synchronously so the latest
rem launcher, engine and license endpoint are active on this very launch and the
rem update is never killed when the window closes. Never touches OpenCode.
if not defined TASKVEDA_NO_AUTOUPDATE (
  if exist "%~dp0auto-update.ps1" (
    powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0auto-update.ps1" >nul 2>&1
  ) else if exist "%TASKVEDA_AI_HOME%\auto-update.ps1" (
    powershell -NoProfile -ExecutionPolicy Bypass -File "%TASKVEDA_AI_HOME%\auto-update.ps1" >nul 2>&1
  )
)

if "%~1"=="--version" goto :version
if "%~1"=="-v" goto :version
if "%~1"=="version" goto :version
if "%~1"=="--help" goto :help
if "%~1"=="-h" goto :help
if "%~1"=="help" goto :help
if "%~1"=="license" goto :license
if "%~1"=="activate" goto :license
if "%~1"=="update" goto :update

set "TV_ACT="
if exist "%TASKVEDA_AI_HOME%\activate-license.ps1" set "TV_ACT=%TASKVEDA_AI_HOME%\activate-license.ps1"
if not defined TV_ACT if exist "%~dp0activate-license.ps1" set "TV_ACT=%~dp0activate-license.ps1"
if not defined TV_ACT if exist "%USERPROFILE%\.local\bin\activate-license.ps1" set "TV_ACT=%USERPROFILE%\.local\bin\activate-license.ps1"
if not defined TV_ACT (
  echo TaskVeda AI license check is missing. Fix: re-run the TaskVeda AI installer. 1>&2
  echo Mail support@taskveda.in or text +91 99663 67583 1>&2
  exit /b 1
)
powershell -NoProfile -ExecutionPolicy Bypass -File "%TV_ACT%"
if errorlevel 1 exit /b 1

if "%~1"=="__activate__" (
  echo TaskVeda AI license is active on this device.
  exit /b 0
)
if "%~1"=="mcp" goto :mcp
if defined TV_BINARY goto :run_branded
echo TaskVeda AI engine not found. Fix: re-run the TaskVeda AI installer (install.ps1) 1>&2
exit /b 1

:run_branded
"%TV_BINARY%" --standalone %*
exit /b %ERRORLEVEL%

:run_exe
"%USERPROFILE%\.opencode\bin\opencode.exe" --standalone %*
exit /b %ERRORLEVEL%

:run_path
opencode --standalone %*
exit /b %ERRORLEVEL%

:mcp
if defined TV_BINARY goto :mcp_branded
echo TaskVeda AI engine not found. Fix: re-run the TaskVeda AI installer (install.ps1) 1>&2
exit /b 1

:mcp_branded
"%TV_BINARY%" %*
exit /b %ERRORLEVEL%

:mcp_exe
"%USERPROFILE%\.opencode\bin\opencode.exe" %*
exit /b %ERRORLEVEL%

:mcp_path
opencode %*
exit /b %ERRORLEVEL%

:license
echo TaskVeda AI - license activation
echo.
set "TV_ACT="
if exist "%TASKVEDA_AI_HOME%\activate-license.ps1" set "TV_ACT=%TASKVEDA_AI_HOME%\activate-license.ps1"
if not defined TV_ACT if exist "%~dp0activate-license.ps1" set "TV_ACT=%~dp0activate-license.ps1"
if not defined TV_ACT if exist "%USERPROFILE%\.local\bin\activate-license.ps1" set "TV_ACT=%USERPROFILE%\.local\bin\activate-license.ps1"
if defined TV_ACT (
  powershell -NoProfile -ExecutionPolicy Bypass -File "%TV_ACT%" force
  if errorlevel 1 exit /b 1
  echo Your access is now active. Run: taskveda
  exit /b 0
)
echo License activation script not found. Re-run the TaskVeda AI installer. 1>&2
exit /b 1

:update
shift
echo TaskVeda AI is pinned to your TaskVeda-branded build.
echo Free models refresh automatically - reopen TaskVeda AI and check /models.
exit /b 0

:update_exe
"%USERPROFILE%\.opencode\bin\opencode.exe" upgrade %*
exit /b %ERRORLEVEL%

:update_path
opencode upgrade %*
exit /b %ERRORLEVEL%

:version
echo TaskVeda AI v%TASKVEDA_AI_VERSION%
echo Core: TaskVeda AI branded runtime
echo Built by TaskVeda - Your Career. Our Mission.
exit /b 0

:help
echo TaskVeda AI v%TASKVEDA_AI_VERSION% - the coding agent built for students
echo Built by TaskVeda - https://www.taskveda.in
echo.
echo Common commands:
echo   taskveda                                   Start TaskVeda AI (interactive)
echo   taskveda run "Build me a study notes app"  Build something in one line
echo   taskveda update                            Refresh TaskVeda AI models
echo   taskveda license                           Activate or upgrade your license key
echo   taskveda mcp list                          List MCP servers
echo   taskveda --version                         Show version
echo.
echo Inside TaskVeda AI:
echo   /models   Switch free AI models
echo   /license key  Paste a new/upgrade license key
echo   /connect  Add your own API key
echo.
exit /b 0
