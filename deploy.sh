#!/bin/bash

# Vani Voice AI - Simple Deployment Script
# This script deploys the Vani Voice AI MVP

set -e  # Exit on error

echo "================================================"
echo "  Vani Voice AI - MVP Deployment"
echo "================================================"
echo ""

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Check if Docker is installed
if ! command -v docker &> /dev/null; then
    echo -e "${RED}Error: Docker is not installed${NC}"
    echo "Please install Docker first: https://docs.docker.com/get-docker/"
    exit 1
fi

# Check if Docker Compose is available
if ! command -v docker-compose &> /dev/null && ! docker compose version &> /dev/null; then
    echo -e "${RED}Error: Docker Compose is not installed${NC}"
    echo "Please install Docker Compose: https://docs.docker.com/compose/install/"
    exit 1
fi

# Determine docker compose command
if docker compose version &> /dev/null; then
    DOCKER_COMPOSE="docker compose"
else
    DOCKER_COMPOSE="docker-compose"
fi

echo -e "${GREEN}✓ Docker is installed${NC}"
echo ""

# Check if .env file exists, if not create from example
if [ ! -f .env ]; then
    echo -e "${YELLOW}Creating .env file from template...${NC}"
    if [ -f .env.example ]; then
        cp .env.example .env
        # Generate a random secret key
        SECRET_KEY=$(openssl rand -hex 32 2>/dev/null || cat /dev/urandom | tr -dc 'a-zA-Z0-9' | fold -w 32 | head -n 1)
        sed -i.bak "s/change-this-to-a-random-secret-key/${SECRET_KEY}/" .env
        rm -f .env.bak
        echo -e "${GREEN}✓ .env file created with random secret key${NC}"
    fi
fi

echo "Deployment Options:"
echo "1. Deploy with Docker Compose (recommended)"
echo "2. Build Docker image only"
echo "3. Run without Docker (requires Python 3.11+)"
echo "4. Stop running deployment"
echo ""
read -p "Select option [1-4]: " option

case $option in
    1)
        echo ""
        echo -e "${GREEN}Deploying with Docker Compose...${NC}"
        echo ""

        # Stop any existing containers
        $DOCKER_COMPOSE down 2>/dev/null || true

        # Build and start
        $DOCKER_COMPOSE up -d --build

        echo ""
        echo -e "${GREEN}================================================${NC}"
        echo -e "${GREEN}  Deployment Complete!${NC}"
        echo -e "${GREEN}================================================${NC}"
        echo ""
        echo "Vani Voice AI is now running!"
        echo ""
        echo "Access the dashboard at: http://localhost:5000"
        echo "API health check: http://localhost:5000/health"
        echo ""
        echo "Commands:"
        echo "  View logs: $DOCKER_COMPOSE logs -f"
        echo "  Stop: $DOCKER_COMPOSE down"
        echo "  Restart: $DOCKER_COMPOSE restart"
        echo ""
        ;;

    2)
        echo ""
        echo -e "${GREEN}Building Docker image...${NC}"
        docker build -t vani-voice-ai:latest .
        echo ""
        echo -e "${GREEN}✓ Image built successfully${NC}"
        echo ""
        echo "To run the image:"
        echo "  docker run -d -p 5000:5000 -v vani-data:/data vani-voice-ai:latest"
        echo ""
        ;;

    3)
        echo ""
        echo -e "${GREEN}Running without Docker...${NC}"
        echo ""

        # Check Python
        if ! command -v python3 &> /dev/null; then
            echo -e "${RED}Error: Python 3 is not installed${NC}"
            exit 1
        fi

        # Check Python version
        PYTHON_VERSION=$(python3 -c 'import sys; print(".".join(map(str, sys.version_info[:2])))')
        echo "Python version: $PYTHON_VERSION"

        # Install dependencies
        echo "Installing Python dependencies..."
        pip3 install -r requirements-python.txt

        # Create data directory
        mkdir -p data

        # Set environment variables
        export DATABASE_PATH=./data/vani_voice.db
        export PORT=5000
        export DEBUG=True

        echo ""
        echo -e "${GREEN}Starting application...${NC}"
        echo ""
        python3 app.py
        ;;

    4)
        echo ""
        echo -e "${YELLOW}Stopping deployment...${NC}"
        $DOCKER_COMPOSE down
        echo -e "${GREEN}✓ Stopped${NC}"
        echo ""
        ;;

    *)
        echo -e "${RED}Invalid option${NC}"
        exit 1
        ;;
esac
