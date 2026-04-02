@echo off
REM BridgeFlow Setup Script for Windows
REM This script helps you set up the BridgeFlow application quickly

echo.
echo ========================================
echo    BridgeFlow Setup Script
echo ========================================
echo.

REM Check if Node.js is installed
where node >nul 2>nul
if %errorlevel% neq 0 (
    echo [ERROR] Node.js is not installed
    echo Please install Node.js v18 or higher from https://nodejs.org
    pause
    exit /b 1
)

echo [OK] Node.js detected: 
node -v
echo.

REM Check if npm is installed
where npm >nul 2>nul
if %errorlevel% neq 0 (
    echo [ERROR] npm is not installed
    pause
    exit /b 1
)

echo [OK] npm detected:
npm -v
echo.

REM Install dependencies
echo Installing dependencies...
echo.
call npm install

if %errorlevel% neq 0 (
    echo [ERROR] Failed to install dependencies
    pause
    exit /b 1
)

echo [OK] Dependencies installed successfully
echo.

REM Create .env file
if exist .env (
    echo [WARNING] .env file already exists
    set /p overwrite="Do you want to overwrite it? (y/N): "
    if /i "%overwrite%"=="y" (
        copy /y .env.example .env >nul
        echo [OK] .env file created
    ) else (
        echo Keeping existing .env file
    )
) else (
    copy /y .env.example .env >nul
    echo [OK] .env file created
)

echo.
echo ========================================
echo    Configuration Setup
echo ========================================
echo.
echo You need to configure Supabase credentials in the .env file
echo.
echo Steps to get Supabase credentials:
echo 1. Go to https://supabase.com
echo 2. Create a new project (or use existing)
echo 3. Go to Project Settings -^> API
echo 4. Copy 'Project URL' and 'anon public' key
echo.

set /p configure="Do you want to enter Supabase credentials now? (y/N): "

if /i "%configure%"=="y" (
    echo.
    set /p SUPABASE_URL="Enter your Supabase URL: "
    set /p SUPABASE_ANON_KEY="Enter your Supabase Anon Key: "
    
    REM Update .env file using PowerShell
    powershell -Command "(gc .env) -replace 'SUPABASE_URL=.*', 'SUPABASE_URL=%SUPABASE_URL%' | Out-File -encoding ASCII .env"
    powershell -Command "(gc .env) -replace 'SUPABASE_ANON_KEY=.*', 'SUPABASE_ANON_KEY=%SUPABASE_ANON_KEY%' | Out-File -encoding ASCII .env"
    
    echo [OK] Credentials saved to .env
) else (
    echo.
    echo [WARNING] Please manually edit the .env file and add your Supabase credentials
)

echo.
echo ========================================
echo    Database Setup
echo ========================================
echo.
echo Next steps:
echo 1. Go to your Supabase project dashboard
echo 2. Navigate to SQL Editor
echo 3. Copy the contents of database\schema.sql
echo 4. Paste and run the SQL script
echo.

pause

echo.
echo ========================================
echo    Setup Complete!
echo ========================================
echo.
echo To start the development server:
echo   npm run dev
echo.
echo To start the production server:
echo   npm start
echo.
echo The application will be available at:
echo   http://localhost:3000
echo.
echo Additional Resources:
echo   - README.md - Full documentation
echo   - API.md - API documentation
echo   - DEPLOYMENT.md - Deployment guides
echo.
echo Happy coding!
echo.

pause
