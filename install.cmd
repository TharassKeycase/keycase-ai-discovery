@echo off
rem Windows installer: runs install.ps1 without changing your PowerShell execution policy.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0install.ps1" %*
set RESULT=%ERRORLEVEL%
rem keep the window open when started by double-click
echo %CMDCMDLINE% | find /i "/c" >nul && pause
exit /b %RESULT%
