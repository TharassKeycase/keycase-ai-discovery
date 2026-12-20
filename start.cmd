@echo off
rem Starts the Keycase AI discovery agent (settings in .env). Stop it with Ctrl+C.
cd /d "%~dp0"
if not exist ".venv\Scripts\python.exe" (
  echo Not installed yet. Run install.cmd first.
  echo %CMDCMDLINE% | find /i "/c" >nul && pause
  exit /b 1
)
".venv\Scripts\python.exe" discovery_agent.py %*
set RESULT=%ERRORLEVEL%
echo %CMDCMDLINE% | find /i "/c" >nul && pause
exit /b %RESULT%
