#!/bin/bash

# WEARVO Production Setup Script
# This script sets up the complete WEARVO system locally

set -e

echo "🚀 Setting up WEARVO Production System"
echo "====================================="

# Check if Docker is installed
if ! command -v docker &> /dev/null; then
    echo "❌ Docker is not installed. Please install Docker first."
    exit 1
fi

# Check if Docker Compose is available
if ! command -v docker-compose &> /dev/null && ! docker compose version &> /dev/null; then
    echo "❌ Docker Compose is not available. Please install Docker Compose."
    exit 1
fi

echo "✅ Docker environment detected"

# Create .env.local if it doesn't exist
if [ ! -f ".env.local" ]; then
    echo "📝 Creating .env.local from template..."
    cp .env.example .env.local
    echo "⚠️  Please edit .env.local with your Supabase credentials before continuing."
    echo "   Required: SUPABASE_URL, SUPABASE_SERVICE_KEY, NEXT_PUBLIC_SUPABASE_URL, NEXT_PUBLIC_SUPABASE_ANON_KEY"
    read -p "Press Enter after updating .env.local..."
fi

# Load environment variables
if [ -f ".env.local" ]; then
    export $(grep -v '^#' .env.local | xargs)
fi

# Start the system
echo "🏗️  Building and starting WEARVO services..."

if command -v docker-compose &> /dev/null; then
    docker-compose -f infra/docker-compose.yml up --build -d
else
    docker compose -f infra/docker-compose.yml up --build -d
fi

echo "⏳ Waiting for services to be ready..."
sleep 10

# Check if services are running
echo "🔍 Checking service health..."

# Check backend
if curl -f http://localhost:8000/health &> /dev/null; then
    echo "✅ Backend API is running on http://localhost:8000"
else
    echo "❌ Backend API failed to start"
fi

# Check AI service
if curl -f http://localhost:8001/health &> /dev/null; then
    echo "✅ AI Service is running on http://localhost:8001"
else
    echo "❌ AI Service failed to start"
fi

# Check frontend
if curl -f http://localhost:3000 &> /dev/null; then
    echo "✅ Frontend is running on http://localhost:3000"
else
    echo "❌ Frontend failed to start"
fi

echo ""
echo "🎉 WEARVO Production System is ready!"
echo ""
echo "📋 Next steps:"
echo "1. Open http://localhost:3000 in your browser"
echo "2. Create a Supabase project and update .env.local"
echo "3. Run the database schema: psql -h localhost -U wearvo_user -d wearvo -f supabase/schema.sql"
echo "4. Run the seed data: psql -h localhost -U wearvo_user -d wearvo -f supabase/seed.sql"
echo ""
echo "🛠️  Useful commands:"
echo "• View logs: docker-compose -f infra/docker-compose.yml logs -f [service]"
echo "• Stop system: docker-compose -f infra/docker-compose.yml down"
echo "• Rebuild: docker-compose -f infra/docker-compose.yml up --build"
echo ""
echo "📚 Services:"
echo "• Frontend: http://localhost:3000"
echo "• Backend API: http://localhost:8000"
echo "• AI Service: http://localhost:8001"
echo "• Database: localhost:5432"