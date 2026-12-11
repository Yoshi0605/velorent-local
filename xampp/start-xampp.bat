@echo off
cd /d "%~dp0.."

if not exist "node_modules" (
  echo Installing npm dependencies...
  call npm install
  if errorlevel 1 (
    pause
    exit /b 1
  )
)

echo.
echo Starting VeloRent on http://localhost:3000 connected to XAMPP MySQL (127.0.0.1:3306/velorent)...
echo Make sure MySQL is started in XAMPP Control Panel!
echo.
call npm run dev:xampp
pause
