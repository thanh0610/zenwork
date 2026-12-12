@echo off
setlocal
set "PATH=%LOCALAPPDATA%\Programs\nodejs;%PATH%"
cd /d "%~dp0"

netstat -ano | findstr ":3000 " | findstr "LISTENING" >nul 2>&1
if %errorlevel%==0 (
  echo ZenWork dang chay san tai http://localhost:3000 — dang mo trinh duyet...
  start "" http://localhost:3000
  timeout /t 2 >nul
  exit /b 0
)

echo Dang khoi dong ZenWork Workspace tai http://localhost:3000 ...
if exist ".next\required-server-files.json" (
  start "" http://localhost:3000
  npm.cmd run start -- -p 3000
) else (
  start "" http://localhost:3000
  npm.cmd run dev -- -p 3000
)
