# 🌬️ DELHI BREATHES

> **Real-Time Air Intelligence for a Healthier Delhi**

A production-grade AQI monitoring, prediction, and decision-support platform for Delhi NCR region with multi-source validation using regression-based algorithms.

![Delhi Breathes](https://img.shields.io/badge/Status-Production%20Ready-green)
![License](https://img.shields.io/badge/License-MIT-blue)
![Node](https://img.shields.io/badge/Node-18+-brightgreen)
![React](https://img.shields.io/badge/React-18-blue)

## 🎯 Features

### For Citizens (User Mode)
- **Live AQI Monitoring** - Real-time air quality data from multiple sources (CPCB, AQICN, OpenWeather, IQAir)
- **Validated AQI** - Regression-based validation across multiple datasets with NASA FIRMS fire data integration
- **City Search** - Search and monitor AQI for any city in India
- **Pollutant Validation** - Individual pollutant values validated using regression models
- **Health Advisory** - Personalized recommendations based on user category
- **Safe Route Finder** - Find the least polluted route between locations
- **6hr/24hr Predictions** - Backend-connected Python ML forecasting with trained LSTM fallback support
- **AI Insights** - Pollution source analysis and prevention tips
- **Interactive Map** - Visual representation of AQI across Delhi NCR

### For Policy Makers (Policy Mode)
- **GRAP Status Dashboard** - Current Graded Response Action Plan stage
- **Zone Severity Analysis** - Priority ranking of all regions
- **Hotspot Detection** - Satellite-based fire/pollution hotspot mapping
- **Early Warning System** - Predictive alerts for pollution spikes
- **Action Cards** - Prioritized intervention recommendations
- **Resource Allocation** - Data-driven deployment suggestions

## 🚀 Quick Start

### Prerequisites
- Node.js 18+
- Python 3.8+
- npm or yarn
- MongoDB (optional, for gamification features)

### Installation

1. **Clone the repository**
```bash
git clone <repository-url>
cd SIH25216_Green.Gamers
```

2. **Install Backend Dependencies**
```bash
cd backend
npm install
cd ..
```

3. **Install Frontend Dependencies**
```bash
cd frontend
npm install
cd ..
```

4. **Install Python Dependencies**
```bash
# For gamification server
pip install -r requirements_gamification.txt

# For ML/AQI forecasting server
cd aqi-forecasting
pip install -r requirements.txt
cd ..
```

5. **Configure Environment Variables**

Create `.env` files:
- Root `.env` - Main configuration
- `backend/.env` - Backend configuration
- `aqi-forecasting/.env` - ML server configuration

See "API Keys Required" section below for required keys.

### Running the Project

#### Option 1: Using Batch Script (Windows)
```bash
start_all_servers.bat
```

#### Option 2: Manual Start

**Terminal 1 - Gamification Server (Port 8000)**
```bash
python gamification_server.py
```

**Terminal 2 - ML/AQI Forecasting Server (Port 8001)**
```bash
cd aqi-forecasting
python run_api.py
```

**Terminal 3 - Node.js Backend (Port 5000)**
```bash
cd backend
npm run dev
```

**Terminal 4 - Frontend (Port 3000)**
```bash
cd frontend
npm run dev
```

### Server URLs
- **Frontend**: http://localhost:3000
- **Backend API**: http://localhost:5000
- **Gamification API**: http://localhost:8000
- **ML/AQI Forecasting API**: http://localhost:8001

## 🔑 API Keys Required

Get free API keys from these providers:

| Provider | Purpose | Get Key |
|----------|---------|---------|
| WAQI/AQICN | Real-time AQI data | [aqicn.org/data-platform/token](https://aqicn.org/data-platform/token/) |
| OpenWeather | Backup AQI + Weather | [openweathermap.org/api](https://openweathermap.org/api) |
| IQAir | Additional AQI source | [iqair.com](https://www.iqair.com/us/air-pollution-data-api) |
| NASA FIRMS | Fire hotspots | [firms.modaps.eosdis.nasa.gov](https://firms.modaps.eosdis.nasa.gov/api/area/) |
| OpenRouteService | Route planning | [openrouteservice.org](https://openrouteservice.org/dev/#/signup) |

**Note:** The system works with fallback/sample data if API keys are not configured.

## 📡 API Endpoints

### AQI Data
- `GET /api/aqi?lat=28.61&lon=77.20` - Get AQI by coordinates
- `GET /api/aqi/ncr` - Get all Delhi NCR regions AQI
- `GET /api/aqi/realtime?lat=&lon=` - Get real-time multi-source AQI with validation
- `GET /api/aqi/health?lat=&lon=&category=` - Health recommendations

### Validation
- `GET /api/aqi/validate?lat=&lon=` - Get validated AQI using regression model
- `GET /api/pollutants/validate?lat=&lon=&pollutant=` - Get validated pollutant value

### Hotspots
- `GET /api/hotspots` - Get fire/pollution hotspots
- `GET /api/hotspots/clusters` - Get clustered hotspots

### Routes
- `GET /api/routes/safe?originLat=&originLon=&destLat=&destLon=&mode=` - Safe route
- `GET /api/routes/compare` - Compare routes by transport mode

### Predictions
- `GET /api/predictions` - Full prediction data
- `GET /api/predictions/6h` - 6-hour forecast
- `GET /api/predictions/24h` - 24-hour forecast

### AI Insights
- `GET /api/insights` - Comprehensive AI analysis
- `GET /api/insights/policy` - Policy maker insights
- `GET /api/insights/actions` - Action recommendations

## 🏗️ Tech Stack

### Backend
- **Runtime:** Node.js 18+
- **Framework:** Express.js
- **Database:** MongoDB (for gamification and user data)
- **Caching:** node-cache (120s TTL)
- **Security:** Helmet, CORS, Rate Limiting
- **Logging:** Winston

### Frontend
- **Framework:** React 18 + Vite
- **Styling:** Tailwind CSS
- **Charts:** Recharts
- **Maps:** Leaflet.js + React-Leaflet
- **Animations:** Framer Motion
- **Icons:** Lucide React

### ML/AI Services
- **Gamification Engine:** Python/FastAPI
- **AQI Forecasting:** Python/FastAPI with LSTM, Random Forest, XGBoost, and Node backend integration
- **Validation Engine:** Regression-based multi-source validation

## 📁 Project Structure

```
SIH25216_Green.Gamers/
├── backend/
│   ├── src/
│   │   ├── config/          # Configuration
│   │   ├── controllers/     # Route handlers
│   │   ├── services/        # Business logic
│   │   │   ├── aqiService.js        # AQI data fetching
│   │   │   ├── realtimeAqiService.js # Multi-source AQI
│   │   │   ├── validationEngine.js  # Regression validation
│   │   │   ├── hotspotService.js    # NASA FIRMS integration
│   │   │   ├── routeService.js      # Safe route calculation
│   │   │   └── predictionService.js # ML predictions
│   │   ├── routes/          # API routes
│   │   └── server.js        # Entry point
│   └── package.json
│
├── frontend/
│   ├── src/
│   │   ├── components/
│   │   │   ├── AQI/         # AQI card and validation views
│   │   │   ├── dashboard/   # Main dashboard components
│   │   │   ├── charts/      # Recharts visualizations
│   │   │   └── map/         # Leaflet map components
│   │   ├── utils/
│   │   │   └── validationEngine.js # Frontend validation
│   │   └── services/        # API client
│   └── package.json
│
├── aqi-forecasting/         # ML/AQI Forecasting service
│   ├── api/
│   ├── models/
│   └── run_api.py
│
├── gamification_engine/    # Gamification service
│   └── gamification_server.py
│
└── README.md
```

## 🔬 AQI Validation System

The platform uses a regression-based validation system to compute validated AQI and pollutant values from multiple independent sources.

### AQI Regression Formula

```
AQI_validated = β₀ + β₁·AQI_CPCB + β₂·AQI_AQICN + β₃·AQI_OpenWeather + β₄·AQI_IQAir + β₅·FireIndex
```

Where:
- `FireIndex = log(1 + FIRMS_fire_count_25km)`
- Coefficients (β₀, β₁, β₂, β₃, β₄, β₅) are determined through regression analysis

### Pollutant Regression Formula

For each pollutant independently:
```
Pollutant_validated = α₀ + α₁·CPCB + α₂·AQICN + α₃·OpenWeather + α₄·IQAir
```

### Features
- **Multi-source validation** - Combines CPCB, AQICN, OpenWeather, and IQAir
- **Fire data integration** - Uses NASA FIRMS fire count as contextual variable
- **Deterministic outputs** - Same city → same validated result
- **No NaN/undefined values** - Robust error handling

## 🐳 Docker Deployment

### Using Docker Compose

```bash
# Build and run all services
docker-compose up --build

# Run in background
docker-compose up -d
```

## 📊 AQI Standards

Using Indian AQI standards:

| AQI | Level | Color | Health Implications |
|-----|-------|-------|---------------------|
| 0-50 | Good | Green | Minimal impact |
| 51-100 | Satisfactory | Light Green | Minor breathing discomfort |
| 101-200 | Moderate | Yellow | Breathing discomfort to sensitive people |
| 201-300 | Poor | Orange | Breathing discomfort to all |
| 301-400 | Very Poor | Red | Respiratory illness on prolonged exposure |
| 401-500 | Severe | Maroon | Health warnings, emergency conditions |

## 🔒 Security Features

- ✅ Helmet.js security headers
- ✅ CORS protection
- ✅ Rate limiting (100 req/min)
- ✅ Input validation
- ✅ No exposed API keys (server-side only)
- ✅ Environment variable configuration

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Submit a pull request

## 📄 License

MIT License - See LICENSE file for details.

## 🙏 Data Sources & Credits

- **CPCB** - Central Pollution Control Board (Official Indian AQI)
- **WAQI/AQICN** - World Air Quality Index Project
- **OpenWeatherMap** - Weather and pollution data
- **IQAir** - Air quality monitoring network
- **NASA FIRMS** - Fire Information for Resource Management
- **OpenRouteService** - Routing and navigation

---

Built with ❤️ for Delhi NCR | **#DelhiBreathe**
