@echo off
echo Starting WEARVO Services...
echo.

echo Opening 3 PowerShell windows for services...
echo Window 1: AI Service (port 8001)
echo Window 2: Backend (port 9000)
echo Window 3: Frontend (port 3000)
echo.

start powershell -NoExit -Command "cd C:\Users\varun\wearvo\ai-services\user-analysis; python main.py"
timeout /t 2 /nobreak > nul

start powershell -NoExit -Command "cd C:\Users\varun\wearvo\backend; npm run dev"
timeout /t 2 /nobreak > nul

start powershell -NoExit -Command "cd C:\Users\varun\wearvo\frontend; npm run dev"
timeout /t 2 /nobreak > nul

echo.
echo Services starting... Check each window for status.
echo Once all are running, open: http://localhost:3000
echo.
pause