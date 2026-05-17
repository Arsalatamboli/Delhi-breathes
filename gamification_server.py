# gamification_server.py
"""
Standalone FastAPI server for DelhiBreathes Gamification Engine.
Run this alongside the Node.js backend.
"""
import os
import sys
from fastapi import FastAPI, Request
from fastapi.middleware.cors import CORSMiddleware
from motor.motor_asyncio import AsyncIOMotorClient
from contextlib import asynccontextmanager

# Add gamification_engine to path
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from api.gamification_routes import router as gamification_router
from api.alerts_routes import router as alerts_router
from gamification_engine.seed import seed_all

# Load environment variables
from dotenv import load_dotenv
load_dotenv()

# Ensure JWT_SECRET is set (required for alerts authentication)
# This must match the JWT_SECRET used by the Node.js backend
if not os.getenv("JWT_SECRET") and not os.getenv("VERIFICATION_TOKEN_SECRET"):
    # Try to load from backend/.env if not in root .env
    # Try multiple possible paths
    possible_paths = [
        os.path.join(os.path.dirname(__file__), "backend", ".env"),
        os.path.join(os.getcwd(), "backend", ".env"),
    ]
    
    jwt_secret = None
    for backend_env_path in possible_paths:
        if os.path.exists(backend_env_path):
            try:
                from dotenv import dotenv_values
                backend_env = dotenv_values(backend_env_path)
                jwt_secret = backend_env.get("JWT_SECRET") or backend_env.get("VERIFICATION_TOKEN_SECRET")
                if jwt_secret:
                    os.environ["JWT_SECRET"] = jwt_secret
                    if not os.getenv("VERIFICATION_TOKEN_SECRET"):
                        os.environ["VERIFICATION_TOKEN_SECRET"] = jwt_secret
                    print(f"[OK] Loaded JWT_SECRET from: {backend_env_path}")
                    break
            except Exception as e:
                print(f"[WARN] Could not load from {backend_env_path}: {e}")
                continue
    
    # Set default if still not found
    if not os.getenv("JWT_SECRET"):
        default_secret = "localtestsecret"
        os.environ["JWT_SECRET"] = default_secret
        os.environ["VERIFICATION_TOKEN_SECRET"] = default_secret
        print(f"[WARN] JWT_SECRET not found in environment. Using default: {default_secret}")
        print("[INFO] For production, set JWT_SECRET in .env or backend/.env file")
        print(f"[INFO] Make sure JWT_SECRET matches the Node.js backend secret!")
else:
    # If JWT_SECRET is already set, ensure VERIFICATION_TOKEN_SECRET is also set
    if os.getenv("JWT_SECRET") and not os.getenv("VERIFICATION_TOKEN_SECRET"):
        os.environ["VERIFICATION_TOKEN_SECRET"] = os.getenv("JWT_SECRET")
    elif os.getenv("VERIFICATION_TOKEN_SECRET") and not os.getenv("JWT_SECRET"):
        os.environ["JWT_SECRET"] = os.getenv("VERIFICATION_TOKEN_SECRET")
    print(f"[OK] JWT_SECRET is configured")

# Also set VERIFICATION_TOKEN_SECRET if not present (for compatibility)
if not os.getenv("VERIFICATION_TOKEN_SECRET"):
    os.environ["VERIFICATION_TOKEN_SECRET"] = os.getenv("JWT_SECRET", "localtestsecret")

# MongoDB connection
mongo_client = None
db = None


@asynccontextmanager
async def lifespan(app: FastAPI):
    """Startup and shutdown events."""
    global mongo_client, db
    
    # Startup
    print("[STARTUP] Starting Gamification Engine...")
    
    # Connect to MongoDB with retry logic
    mongodb_uri = os.getenv("MONGODB_URI") or os.getenv("MONGO_URI") or "mongodb://localhost:27017/delhi_breathes"
    print(f"[INFO] Connecting to MongoDB: {mongodb_uri.replace('://', '://***:***@') if '@' in mongodb_uri else mongodb_uri}")
    
    # Retry connection up to 3 times
    max_retries = 3
    retry_delay = 2  # seconds
    
    for attempt in range(1, max_retries + 1):
        try:
            mongo_client = AsyncIOMotorClient(
                mongodb_uri, 
                serverSelectionTimeoutMS=10000,  # Increased timeout
                connectTimeoutMS=10000,
                socketTimeoutMS=45000
            )
            db_name = mongodb_uri.split("/")[-1].split("?")[0]
            if not db_name or db_name == mongodb_uri:
                db_name = "delhi_breathes"  # Default database name
            db = mongo_client[db_name]
            
            # Test connection with timeout
            await mongo_client.admin.command('ping')
            print("[OK] MongoDB connected successfully!")
            
            # Store db in app state
            app.state.db = db
            
            # Seed badges, rewards, and challenges
            try:
                print("[INFO] Seeding badges, rewards, and challenges...")
                await seed_all(db)
                print("[OK] Seeding complete!")
            except Exception as seed_error:
                print(f"[WARNING] Seeding failed (non-critical): {seed_error}")
                print("[INFO] Continuing without seeding...")
            
            # Create index for user_settings collection
            print("[INFO] Creating indexes for user_settings...")
            try:
                await db.user_settings.create_index("user_key", unique=True)
                print("[OK] Index created: user_settings.user_key (unique)")
            except Exception as e:
                print(f"[WARNING] Index creation failed (may already exist): {e}")
            
            print("\n" + "="*60)
            print("GAMIFICATION ENGINE READY")
            print("="*60)
            print(f"Server running on: http://localhost:8000")
            print(f"API Docs: http://localhost:8000/docs")
            print(f"ReDoc: http://localhost:8000/redoc")
            print("="*60 + "\n")
            break  # Success, exit retry loop
            
        except Exception as e:
            if attempt < max_retries:
                print(f"[WARN] MongoDB connection attempt {attempt}/{max_retries} failed: {e}")
                print(f"[INFO] Retrying in {retry_delay} seconds...")
                import asyncio
                await asyncio.sleep(retry_delay)
            else:
                print(f"[ERROR] Failed to connect to MongoDB after {max_retries} attempts: {e}")
                print("[WARNING] Make sure MongoDB is running!")
                print("[INFO] Server will start but database features may not work.")
                print("[INFO] You can:")
                print("   1. Start MongoDB service: net start MongoDB")
                print("   2. Use MongoDB Atlas cloud database")
                print("   3. Update MONGODB_URI in .env file")
                # Don't exit - allow server to start without DB for graceful degradation
                app.state.db = None
                print("\n" + "="*60)
                print("GAMIFICATION ENGINE STARTING (NO DATABASE)")
                print("="*60)
                print(f"Server running on: http://localhost:8000")
                print(f"API Docs: http://localhost:8000/docs")
                print("[WARNING] Database features will not work until MongoDB is connected")
                print("="*60 + "\n")
    
    yield
    
    # Shutdown
    print("\n[SHUTDOWN] Shutting down Gamification Engine...")
    if mongo_client:
        mongo_client.close()
    print("[OK] Shutdown complete!")


# Create FastAPI app
app = FastAPI(
    title="DelhiBreathes Gamification Engine",
    description="Gamification system for DelhiBreathes SIH project",
    version="1.0.0",
    lifespan=lifespan
)

# CORS middleware - Allow frontend on localhost:3000
app.add_middleware(
    CORSMiddleware,
    allow_origins=[
        "http://localhost:3000",
        "http://localhost:3001",
        "http://127.0.0.1:3000",
        "http://127.0.0.1:3001",
    ],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Include routers
app.include_router(gamification_router)
app.include_router(alerts_router)

# Health check
@app.get("/")
async def root():
    return {
        "name": "DelhiBreathes Gamification Engine",
        "version": "1.0.0",
        "status": "running",
        "endpoints": {
            "event": "/gamification/event",
            "summary": "/gamification/summary",
            "leaderboard": "/gamification/leaderboard",
            "rewards": "/gamification/rewards",
            "redeem": "/gamification/redeem",
            "redemptions": "/gamification/redemptions",
            "alerts_enable": "/user/alerts/enable",
            "alerts_status": "/user/alerts/status",
            "alerts_disable": "/user/alerts/disable",
            "docs": "/docs"
        }
    }


@app.get("/health")
async def health(request: Request):
    """Health check endpoint."""
    try:
        db = request.app.state.db
        if db is not None:
            await db.command('ping')
            return {"status": "healthy", "database": "connected"}
        else:
            return {"status": "degraded", "database": "not_connected", "message": "Server running but database not available"}
    except Exception as e:
        return {"status": "unhealthy", "database": "disconnected", "error": str(e)}


if __name__ == "__main__":
    import uvicorn
    
    port = int(os.getenv("GAMIFICATION_PORT", 8000))
    host = os.getenv("GAMIFICATION_HOST", "0.0.0.0")
    
    print(f"\n[INFO] Starting Gamification Engine on {host}:{port}\n")
    
    uvicorn.run(
        "gamification_server:app",
        host=host,
        port=port,
        reload=True,
        log_level="info"
    )

