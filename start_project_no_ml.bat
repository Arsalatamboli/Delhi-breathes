@echo off
setlocal enabledelayedexpansion

echo ========================================
echo Delhi Breathes - Project Startup (No ML)
echo ========================================
echo.

REM ============================================
REM Step 1: Check Prerequisites
REM ============================================
echo [1/7] Checking prerequisites...

REM Check Python
python --version >nul 2>&1
if errorlevel 1 (
    echo [ERROR] Python is not installed or not in PATH
    pause
    exit /b 1
)
echo [OK] Python found

REM Check Node.js
node --version >nul 2>&1
if errorlevel 1 (
    echo [ERROR] Node.js is not installed or not in PATH
    pause
    exit /b 1
)
echo [OK] Node.js found

REM Check npm
npm --version >nul 2>&1
if errorlevel 1 (
    echo [ERROR] npm is not installed
    pause
    exit /b 1
)
echo [OK] npm found

echo.

REM ============================================
REM Step 2: Kill processes on required ports
REM ============================================
echo [2/7] Checking for port conflicts...

for /f "tokens=5" %%a in ('netstat -ano ^| findstr ":8000" ^| findstr "LISTENING"') do (
    echo [INFO] Killing process on port 8000 (PID: %%a)
    taskkill /F /PID %%a >nul 2>&1
)

for /f "tokens=5" %%a in ('netstat -ano ^| findstr ":5000" ^| findstr "LISTENING"') do (
    echo [INFO] Killing process on port 5000 (PID: %%a)
    taskkill /F /PID %%a >nul 2>&1
)

for /f "tokens=5" %%a in ('netstat -ano ^| findstr ":3000" ^| findstr "LISTENING"') do (
    echo [INFO] Killing process on port 3000 (PID: %%a)
    taskkill /F /PID %%a >nul 2>&1
)

timeout /t 2 /nobreak >nul
echo [OK] Ports cleared

echo.

REM ============================================
REM Step 3: Check MongoDB Connection
REM ============================================
echo [3/7] Checking MongoDB connection...

REM Check if MongoDB service is running
sc query MongoDB >nul 2>&1
if errorlevel 1 (
    echo [WARN] MongoDB service not found or not running
    echo [INFO] Attempting to start MongoDB...
    net start MongoDB >nul 2>&1
    if errorlevel 1 (
        echo [WARN] Could not start MongoDB service automatically
        echo [INFO] Please ensure MongoDB is running manually
        echo [INFO] You can start it with: net start MongoDB
        echo [INFO] Or use MongoDB Atlas cloud database
        timeout /t 3 /nobreak >nul
    ) else (
        echo [OK] MongoDB service started
        timeout /t 3 /nobreak >nul
    )
) else (
    echo [OK] MongoDB service found
    for /f "tokens=3" %%a in ('sc query MongoDB ^| findstr "STATE"') do (
        if "%%a"=="RUNNING" (
            echo [OK] MongoDB service is running
        ) else (
            echo [INFO] Starting MongoDB service...
            net start MongoDB >nul 2>&1
            timeout /t 3 /nobreak >nul
        )
    )
)

REM Test MongoDB connection
echo [INFO] Testing MongoDB connection...
node -e "const mongoose = require('mongoose'); mongoose.connect('mongodb://127.0.0.1:27017/delhi_breathes', {serverSelectionTimeoutMS: 3000}).then(() => {console.log('OK'); process.exit(0);}).catch(() => {console.log('FAIL'); process.exit(1);});" >nul 2>&1
if errorlevel 1 (
    echo [WARN] MongoDB connection test failed
    echo [INFO] Will continue anyway - MongoDB may be on different host/port
    echo [INFO] Update MONGODB_URI in .env if using cloud MongoDB
) else (
    echo [OK] MongoDB connection successful
)

echo.

REM ============================================
REM Step 4: Create .env files if missing
REM ============================================
echo [4/7] Setting up environment files...

if not exist ".env" (
    echo [INFO] Creating .env file...
    (
        echo # Main Environment Variables for Delhi Breathes Project
        echo.
        echo # MongoDB Configuration
        echo MONGODB_URI=mongodb://localhost:27017/delhi_breathes
        echo MONGO_URI=mongodb://localhost:27017/delhi_breathes
        echo.
        echo # FastAPI Server Ports
        echo GAMIFICATION_PORT=8000
        echo.
        echo # Node.js Backend Port
        echo NODE_PORT=5000
        echo PORT=5000
        echo.
        echo # Frontend Port
        echo FRONTEND_PORT=3000
        echo.
        echo # JWT Secret
        echo JWT_SECRET=localtestsecret
        echo VERIFICATION_TOKEN_SECRET=localtestsecret
        echo.
        echo # CORS Origins
        echo CORS_ORIGINS=*
    ) > .env
    echo [OK] Created .env
) else (
    echo [OK] .env already exists
)

if not exist "backend\.env" (
    echo [INFO] Creating backend/.env file...
    (
        echo # Node.js Backend Environment Variables
        echo.
        echo # MongoDB Configuration
        echo MONGO_URI=mongodb://localhost:27017/delhi_breathes
        echo MONGODB_URI=mongodb://localhost:27017/delhi_breathes
        echo.
        echo # Server Port
        echo PORT=5000
        echo NODE_PORT=5000
        echo.
        echo # JWT Secret (must match root .env)
        echo JWT_SECRET=localtestsecret
        echo VERIFICATION_TOKEN_SECRET=localtestsecret
        echo.
        echo # CORS Origins
        echo CORS_ORIGINS=*
        echo.
        echo # Node Environment
        echo NODE_ENV=development
    ) > backend\.env
    echo [OK] Created backend/.env
) else (
    echo [OK] backend/.env already exists
)

echo.

REM ============================================
REM Step 5: Install dependencies if needed
REM ============================================
echo [5/7] Checking dependencies...

if not exist "frontend\node_modules" (
    echo [INFO] Installing frontend dependencies...
    cd frontend
    call npm install
    if errorlevel 1 (
        echo [ERROR] Frontend dependencies installation failed
        cd ..
        pause
        exit /b 1
    )
    cd ..
    echo [OK] Frontend dependencies installed
) else (
    echo [OK] Frontend dependencies found
)

if not exist "backend\node_modules" (
    echo [INFO] Installing backend dependencies...
    cd backend
    call npm install
    if errorlevel 1 (
        echo [ERROR] Backend dependencies installation failed
        cd ..
        pause
        exit /b 1
    )
    cd ..
    echo [OK] Backend dependencies installed
) else (
    echo [OK] Backend dependencies found
)

REM Check Python dependencies for gamification
python -c "import fastapi" >nul 2>&1
if errorlevel 1 (
    echo [INFO] Installing Python dependencies for gamification...
    pip install -r requirements_gamification.txt >nul 2>&1
    if errorlevel 1 (
        echo [WARN] Python dependencies installation failed
        echo [INFO] You may need to install manually: pip install -r requirements_gamification.txt
    ) else (
        echo [OK] Python dependencies installed
    )
) else (
    echo [OK] Python dependencies found
)

echo.

REM ============================================
REM Step 6: Start all servers (NO ML SERVER)
REM ============================================
echo [6/7] Starting servers (excluding ML FastAPI)...
echo.

REM Start Gamification Server (Port 8000)
echo [INFO] Starting Gamification Server on port 8000...
start "Gamification Server (8000)" cmd /k "cd /d %~dp0 && python gamification_server.py"
timeout /t 3 /nobreak >nul

REM Start Node.js Backend (Port 5000)
echo [INFO] Starting Node.js Backend on port 5000...
start "Node.js Backend (5000)" cmd /k "cd /d %~dp0backend && npm run dev"
timeout /t 3 /nobreak >nul

REM Start Frontend (Port 3000)
echo [INFO] Starting Frontend on port 3000...
start "Frontend (3000)" cmd /k "cd /d %~dp0frontend && npm run dev"
timeout /t 5 /nobreak >nul

echo [OK] All servers started
echo.

REM ============================================
REM Step 7: Verify servers
REM ============================================
echo [7/7] Verifying servers...
echo.

timeout /t 8 /nobreak >nul

REM Test Gamification Server
echo [TEST] Checking Gamification Server (http://localhost:8000)...
curl -s http://localhost:8000/health >nul 2>&1
if errorlevel 1 (
    echo [WARN] Gamification Server may not be ready yet
) else (
    echo [OK] Gamification Server is responding
)

REM Test Node.js Backend
echo [TEST] Checking Node.js Backend (http://localhost:5000)...
curl -s http://localhost:5000/api/health >nul 2>&1
if errorlevel 1 (
    echo [WARN] Node.js Backend may not be ready yet
) else (
    echo [OK] Node.js Backend is responding
)

echo.
echo ========================================
echo [SUCCESS] All servers are starting!
echo ========================================
echo.
echo Server URLs:
echo   - Frontend:        http://localhost:3000
echo   - Node.js Backend: http://localhost:5000
echo   - Gamification:    http://localhost:8000
echo.
echo NOTE: ML FastAPI server (port 8001) was SKIPPED as requested
echo.
echo Keep these windows open while using the app.
echo.
echo If servers show errors, check:
echo   1. MongoDB is running (mongodb://localhost:27017)
echo   2. All dependencies are installed
echo   3. Ports are not blocked by firewall
echo   4. Check individual server windows for detailed error messages
echo.
echo Press any key to exit this window (servers will keep running)...
pause >nul

