@echo off
rem TaskVeda AI launcher (Windows) - isolated replica built on the open-source OpenCode engine (MIT).
setlocal
set "XDG_CONFIG_HOME=%USERPROFILE%\taskveda-ai\config-home"
set "XDG_DATA_HOME=%USERPROFILE%\taskveda-ai\data-home"
set "XDG_CACHE_HOME=%USERPROFILE%\taskveda-ai\cache-home"
set OPENAI_API_KEY=
set ANTHROPIC_API_KEY=
if exist "%USERPROFILE%\.opencode\bin\opencode.exe" (
  "%USERPROFILE%\.opencode\bin\opencode.exe" --standalone %*
) else (
  opencode --standalone %*
)
endlocal
