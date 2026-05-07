@echo off
echo Starting WEARVO Setup...
echo.

echo Step 1: Installing AI Service dependencies...
cd ai-services\user-analysis
pip install -r requirements.txt
if %errorlevel% neq 0 (
    echo ERROR: Failed to install AI service dependencies
    pause
    exit /b 1
)
cd ..\..

echo.
echo Step 2: Installing Backend dependencies...
cd backend
npm install
if %errorlevel% neq 0 (
    echo ERROR: Failed to install backend dependencies
    pause
    exit /b 1
)
cd ..

echo.
echo Step 3: Installing Frontend dependencies...
cd frontend
npm install
if %errorlevel% neq 0 (
    echo ERROR: Failed to install frontend dependencies
    pause
    exit /b 1
)
cd ..

echo.
echo Setup complete! Now you need to:
echo 1. Create Supabase account and get credentials
echo 2. Create .env.local file with your credentials
echo 3. Run the services in separate terminals
echo.
echo Press any key to continue...
pause > nul