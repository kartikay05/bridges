#!/bin/bash

# BridgeFlow Setup Script
# This script helps you set up the BridgeFlow application quickly

set -e  # Exit on error

echo "🌉 BridgeFlow Setup Script"
echo "=========================="
echo ""

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Check if Node.js is installed
if ! command -v node &> /dev/null; then
    echo -e "${RED}❌ Node.js is not installed${NC}"
    echo "Please install Node.js v18 or higher from https://nodejs.org"
    exit 1
fi

NODE_VERSION=$(node -v | cut -d'v' -f2 | cut -d'.' -f1)
if [ "$NODE_VERSION" -lt 18 ]; then
    echo -e "${RED}❌ Node.js version is too old (current: $(node -v))${NC}"
    echo "Please upgrade to Node.js v18 or higher"
    exit 1
fi

echo -e "${GREEN}✅ Node.js $(node -v) detected${NC}"

# Check if npm is installed
if ! command -v npm &> /dev/null; then
    echo -e "${RED}❌ npm is not installed${NC}"
    exit 1
fi

echo -e "${GREEN}✅ npm $(npm -v) detected${NC}"
echo ""

# Install dependencies
echo "📦 Installing dependencies..."
npm install

if [ $? -eq 0 ]; then
    echo -e "${GREEN}✅ Dependencies installed successfully${NC}"
else
    echo -e "${RED}❌ Failed to install dependencies${NC}"
    exit 1
fi

echo ""

# Check if .env file exists
if [ -f .env ]; then
    echo -e "${YELLOW}⚠️  .env file already exists${NC}"
    read -p "Do you want to overwrite it? (y/N): " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        echo "Keeping existing .env file"
    else
        cp .env.example .env
        echo -e "${GREEN}✅ .env file created${NC}"
    fi
else
    cp .env.example .env
    echo -e "${GREEN}✅ .env file created${NC}"
fi

echo ""
echo "🔧 Configuration Setup"
echo "====================="
echo ""
echo "You need to configure Supabase credentials in the .env file"
echo ""
echo "Steps to get Supabase credentials:"
echo "1. Go to https://supabase.com"
echo "2. Create a new project (or use existing)"
echo "3. Go to Project Settings → API"
echo "4. Copy 'Project URL' and 'anon public' key"
echo ""

read -p "Do you want to enter Supabase credentials now? (y/N): " -n 1 -r
echo

if [[ $REPLY =~ ^[Yy]$ ]]; then
    echo ""
    read -p "Enter your Supabase URL: " SUPABASE_URL
    read -p "Enter your Supabase Anon Key: " SUPABASE_ANON_KEY
    
    # Update .env file
    if [[ "$OSTYPE" == "darwin"* ]]; then
        # macOS
        sed -i '' "s|SUPABASE_URL=.*|SUPABASE_URL=$SUPABASE_URL|" .env
        sed -i '' "s|SUPABASE_ANON_KEY=.*|SUPABASE_ANON_KEY=$SUPABASE_ANON_KEY|" .env
    else
        # Linux
        sed -i "s|SUPABASE_URL=.*|SUPABASE_URL=$SUPABASE_URL|" .env
        sed -i "s|SUPABASE_ANON_KEY=.*|SUPABASE_ANON_KEY=$SUPABASE_ANON_KEY|" .env
    fi
    
    echo -e "${GREEN}✅ Credentials saved to .env${NC}"
else
    echo ""
    echo -e "${YELLOW}⚠️  Please manually edit the .env file and add your Supabase credentials${NC}"
fi

echo ""
echo "📊 Database Setup"
echo "================"
echo ""
echo "Next steps:"
echo "1. Go to your Supabase project dashboard"
echo "2. Navigate to SQL Editor"
echo "3. Copy the contents of database/schema.sql"
echo "4. Paste and run the SQL script"
echo ""

read -p "Press Enter once you've completed the database setup..."

echo ""
echo "🎉 Setup Complete!"
echo "=================="
echo ""
echo "To start the development server:"
echo "  npm run dev"
echo ""
echo "To start the production server:"
echo "  npm start"
echo ""
echo "The application will be available at:"
echo "  http://localhost:3000"
echo ""
echo "📚 Additional Resources:"
echo "  - README.md - Full documentation"
echo "  - API.md - API documentation"
echo "  - DEPLOYMENT.md - Deployment guides"
echo ""
echo -e "${GREEN}Happy coding! 🚀${NC}"
