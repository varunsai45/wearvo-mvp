# WEARVO Production Architecture

## System Overview

```
┌─────────────────────────────────────────────────────────────────┐
│                         WEARVO SYSTEM                            │
├─────────────────────────────────────────────────────────────────┤
│                                                                  │
│  ┌──────────────┐    ┌──────────────┐    ┌─────────────────┐   │
│  │   Frontend   │    │   Backend    │    │    AI Services  │   │
│  │   Next.js    │◄──►│   FastAPI    │◄──►│   Python        │   │
│  │   (Port 3000)│    │   (Port 8000)│    │   (Port 8001)   │   │
│  └──────────────┘    └──────────────┘    └─────────────────┘   │
│         │                   │                      │            │
│         │                   │                      │            │
│         ▼                   ▼                      ▼            │
│  ┌─────────────────────────────────────────────────────────┐   │
│  │                    Supabase (PostgreSQL)                 │   │
│  │                   + Storage (Images)                     │   │
│  └─────────────────────────────────────────────────────────┘   │
│                                                                  │
└─────────────────────────────────────────────────────────────────┘
```

## Technology Stack

### Frontend (Next.js)
- React 18, Next.js 16
- Tailwind CSS
- React Query (server state)
- Zustand (client state)
- React Hook Form + Zod (validation)

### Backend API (FastAPI)
- Python 3.11+
- FastAPI + Uvicorn
- Pydantic (validation)
- Celery (async tasks)
- Redis (caching & queue)

### AI Services
- OpenCV (image processing)
- MediaPipe (body/face detection)
- PyTorch (deep learning)
- VITON-HD / IDM-VTON (try-on)
- ControlNet (pose guidance)

### Database
- Supabase (PostgreSQL)
- Row Level Security
- Real-time subscriptions

### Storage
- Supabase Storage (user images)
- S3-compatible (generated try-ons)

---

## Folder Structure

```
wearvo/
├── apps/
│   ├── web/                    # Next.js frontend
│   │   ├── src/
│   │   │   ├── app/            # App router pages
│   │   │   ├── components/     # React components
│   │   │   ├── hooks/          # Custom hooks
│   │   │   ├── stores/         # Zustand stores
│   │   │   ├── lib/            # Utilities
│   │   │   └── types/          # TypeScript types
│   │   └── package.json
│   │
│   ├── api/                    # FastAPI backend
│   │   ├── app/
│   │   │   ├── api/            # API routes
│   │   │   ├── core/           # Config, security
│   │   │   ├── models/         # Pydantic models
│   │   │   ├── services/       # Business logic
│   │   │   └── db/             # Database client
│   │   ├── requirements.txt
│   │   └── main.py
│   │
│   └── ai/                     # AI microservice
│       ├── ai_service/
│       │   ├── body_analysis/  # Body/face detection
│       │   ├── try_on/         # Virtual try-on
│       │   ├── segmentation/   # Image segmentation
│       │   └── utils/          # Image utilities
│       ├── models/             # Pretrained model weights
│       ├── requirements.txt
│       └── main.py
│
├── packages/
│   └── shared/                 # Shared types/utils
│
├── docker/
│   ├── api.Dockerfile
│   ├── ai.Dockerfile
│   └── docker-compose.yml
│
├── supabase/
│   ├── schema.sql
│   ├── seed.sql
│   └── migrations/
│
├── docs/
│   ├── API.md
│   ├── DEPLOYMENT.md
│   └── AI_PIPELINE.md
│
├── .env.example
├── docker-compose.yml
├── package.json
└── README.md
```

---

## API Endpoints

### Backend API (FastAPI)

| Method | Endpoint | Description |
|--------|----------|-------------|
| POST | `/api/v1/analyze` | Analyze user photo, extract body metrics |
| POST | `/api/v1/recommend` | Get outfit recommendations |
| POST | `/api/v1/try-on` | Generate virtual try-on image |
| GET | `/api/v1/profile` | Get user profile |
| PUT | `/api/v1/profile` | Update user preferences |
| GET | `/api/v1/outfits` | List outfits with filters |

### AI Service (Internal)

| Method | Endpoint | Description |
|--------|----------|-------------|
| POST | `/analyze-body` | Body detection + measurements |
| POST | `/analyze-face` | Face shape + skin tone |
| POST | `/segment` | Human/clothing segmentation |
| POST | `/generate-tryon` | Generate try-on image |

---

## Data Flow

### 1. User Upload → Analysis

```
User uploads photo
    │
    ▼
Frontend → Backend API → AI Service
    │                        │
    │                        ▼
    │              MediaPipe detection
    │                        │
    │                        ▼
    │              Body metrics extracted
    │                        │
    ▼                        ▼
Store in Supabase ← Save profile
```

### 2. Recommendations

```
User selects style
    │
    ▼
Backend API → Recommendation Engine
    │              │
    │              ├── Filter by category
    │              ├── Score by body match
    │              └── Adjust for skin tone
    │              │
    ▼              ▼
Return ranked outfits
```

### 3. Virtual Try-On

```
User selects outfit
    │
    ▼
Backend → AI Service (async)
    │
    ├── Segment user image
    ├── Segment clothing
    ├── Apply try-on model
    │
    ▼
Return generated image
```

---

## Database Schema

```sql
-- Users (managed by Supabase Auth)
CREATE TABLE users (
  id UUID PRIMARY KEY REFERENCES auth.users,
  email TEXT UNIQUE NOT NULL,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Body profiles
CREATE TABLE profiles (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID UNIQUE REFERENCES users(id) ON DELETE CASCADE,
  
  -- Body measurements
  body_type TEXT,  -- ectomorph, mesomorph, endomorph
  shoulder_width FLOAT,
  height_ratio FLOAT,
  hip_ratio FLOAT,
  
  -- Face analysis
  face_shape TEXT,  -- oval, round, square, heart, oblong
  face_landmarks JSONB,
  
  -- Skin tone
  skin_tone TEXT,  -- fair, light, medium, olive, dark
  skin_hex_color TEXT,
  
  -- Metadata
  analysis_image_url TEXT,
  confidence_score FLOAT,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- User preferences
CREATE TABLE preferences (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID REFERENCES users(id) ON DELETE CASCADE,
  gender TEXT,  -- male, female, non-binary
  style TEXT,  -- casual, party, traditional, sports
  color_preference TEXT,
  size TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Outfits catalog
CREATE TABLE outfits (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  category TEXT NOT NULL,  -- casual, party, traditional, sports
  gender TEXT NOT NULL,  -- male, female, unisex
  name TEXT NOT NULL,
  description TEXT,
  image_url TEXT NOT NULL,
  price DECIMAL(10,2),
  brand TEXT,
  link TEXT,
  
  -- Attributes for matching
  colors TEXT[],  -- ['black', 'navy']
  tags TEXT[],  -- ['slim-fit', 'breathable']
  body_types TEXT[],  -- ['ectomorph', 'mesomorph']
  
  -- Metrics
  popularity_score FLOAT DEFAULT 0,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Try-on generations
CREATE TABLE try_on_generations (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID REFERENCES users(id),
  outfit_id UUID REFERENCES outfits(id),
  original_image_url TEXT,
  generated_image_url TEXT,
  status TEXT,  -- pending, processing, completed, failed
  created_at TIMESTAMPTZ DEFAULT NOW()
);
```

---

## Deployment Architecture

```
                    ┌─────────────────┐
                    │   Vercel Edge   │
                    │   (Frontend)    │
                    └────────┬────────┘
                             │
                    ┌────────▼────────┐
                    │   Railway/      │
                    │   Render        │
                    │   (FastAPI)     │
                    └────────┬────────┘
                             │
            ┌────────────────┼────────────────┐
            │                │                │
    ┌───────▼───────┐ ┌─────▼─────┐ ┌───────▼───────┐
    │   Supabase    │ │   Redis   │ │   GPU Cloud   │
    │   (Postgres)  │ │  (Cache)  │ │   (AI)        │
    └───────────────┘ └───────────┘ └───────────────┘
```

---

## Local Development

```bash
# Start all services
docker-compose up -d

# Or run individually:
# Frontend
cd apps/web && npm run dev

# Backend
cd apps/api && uvicorn main:app --reload

# AI Service
cd apps/ai && python main.py
```

---

## Performance Targets

| Metric | Target |
|--------|--------|
| Analysis latency | < 3s |
| Recommendation latency | < 500ms |
| Try-on generation | < 30s |
| Frontend LCP | < 2.5s |
| API p95 latency | < 200ms |
