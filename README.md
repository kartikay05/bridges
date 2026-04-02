# 🌉 BridgeFlow - Bridge Progress Dashboard

A full-stack application for tracking bridge construction projects, expenses, and progress across districts.

## 🚀 Features

- **Bridge Management**: Add, view, and delete bridge projects
- **Expense Tracking**: Record monthly expenses for each bridge
- **District Analytics**: Search and view statistics by district
- **Data Export**: Export complete data in CSV or JSON format
- **Real-time Dashboard**: Track total bridges, delayed projects, and budget utilization
- **PostgreSQL Database**: Powered by Supabase for scalability

## 📋 Tech Stack

### Frontend
- HTML5, CSS3, JavaScript (Vanilla)
- Modern glassmorphism UI design
- Responsive layout

### Backend
- Node.js with Express.js
- Supabase (PostgreSQL database)
- RESTful API architecture

## 🛠️ Setup Instructions

### Prerequisites
- Node.js (v18 or higher)
- npm or yarn
- Supabase account (free tier available)

### 1. Clone & Install

```bash
# Install dependencies
npm install
```

### 2. Setup Supabase

1. **Create a Supabase Project**
   - Go to [Supabase](https://supabase.com)
   - Create a new project
   - Wait for the database to be provisioned

2. **Run Database Schema**
   - Go to Supabase Dashboard → SQL Editor
   - Copy contents from `database/schema.sql`
   - Run the SQL script to create tables and indexes

3. **Get Your Credentials**
   - Go to Project Settings → API
   - Copy `Project URL` and `anon public` key

### 3. Configure Environment

```bash
# Copy the example env file
cp .env.example .env

# Edit .env and add your Supabase credentials
# SUPABASE_URL=https://your-project.supabase.co
# SUPABASE_ANON_KEY=your-anon-key
```

### 4. Run the Application

```bash
# Development mode (auto-restart on changes)
npm run dev

# Production mode
npm start
```

The application will be available at `http://localhost:3000`

## 📊 API Endpoints

### Bridges
- `GET /bridges` - Get all bridges
- `POST /addBridge` - Add new bridge
- `DELETE /deleteBridge/:code` - Delete bridge by code
- `GET /delayed` - Get delayed bridges

### Expenses
- `POST /addExpense` - Add monthly expense record

### Analytics
- `GET /district/:name` - Get district statistics

### Export
- `GET /export?format=csv` - Export data as CSV
- `GET /export?format=json` - Export data as JSON

## 🗄️ Database Schema

### Bridges Table
```sql
- id (UUID, Primary Key)
- code (VARCHAR, Unique)
- district (VARCHAR)
- janpad (VARCHAR)
- scheme (VARCHAR)
- initial_budget (DECIMAL)
- revised_budget (DECIMAL)
- is_delayed (BOOLEAN)
- created_at (TIMESTAMP)
- updated_at (TIMESTAMP)
```

### Expenses Table
```sql
- id (UUID, Primary Key)
- bridge_code (VARCHAR, Foreign Key)
- financial_year (VARCHAR)
- april to march (DECIMAL) - 12 months
- created_at (TIMESTAMP)
- updated_at (TIMESTAMP)
```

## 🚀 Deployment Options

### Option 1: Vercel (Recommended for Node.js)

1. **Install Vercel CLI**
```bash
npm i -g vercel
```

2. **Create vercel.json**
```json
{
  "version": 2,
  "builds": [
    {
      "src": "server.js",
      "use": "@vercel/node"
    }
  ],
  "routes": [
    {
      "src": "/(.*)",
      "dest": "server.js"
    }
  ]
}
```

3. **Deploy**
```bash
vercel --prod
```

4. **Add Environment Variables**
   - Go to Vercel Dashboard → Your Project → Settings → Environment Variables
   - Add `SUPABASE_URL` and `SUPABASE_ANON_KEY`

### Option 2: Railway

1. **Install Railway CLI**
```bash
npm i -g @railway/cli
```

2. **Login and Deploy**
```bash
railway login
railway init
railway up
```

3. **Add Environment Variables**
```bash
railway variables set SUPABASE_URL=your_url
railway variables set SUPABASE_ANON_KEY=your_key
```

### Option 3: Render

1. **Create account at [Render](https://render.com)**

2. **Create New Web Service**
   - Connect your repository
   - Build Command: `npm install`
   - Start Command: `npm start`

3. **Add Environment Variables** in Render dashboard

### Option 4: Heroku

```bash
# Install Heroku CLI
npm install -g heroku

# Login and create app
heroku login
heroku create your-app-name

# Set environment variables
heroku config:set SUPABASE_URL=your_url
heroku config:set SUPABASE_ANON_KEY=your_key

# Deploy
git push heroku main
```

### Option 5: DigitalOcean App Platform

1. **Create App** on DigitalOcean
2. **Connect Repository**
3. **Configure**:
   - Build Command: `npm install`
   - Run Command: `npm start`
4. **Add Environment Variables** in App settings

## 📦 Data Export Feature

The application includes a powerful export feature:

### CSV Export
```bash
GET /export?format=csv
```
Downloads a CSV file with:
- All bridges
- Budget information
- Total expenses
- Remaining budget
- Utilization percentage

### JSON Export
```bash
GET /export?format=json
```
Returns structured JSON data for programmatic access.

## 🔒 Security Considerations

1. **Environment Variables**: Never commit `.env` file
2. **API Keys**: Keep Supabase keys secure
3. **Row Level Security**: Enable RLS in Supabase for production
4. **CORS**: Configure CORS properly for production domains
5. **Input Validation**: API validates all inputs

## 📱 Usage Guide

### Adding a Bridge
1. Click "Add Bridge" in sidebar
2. Fill in bridge details (code, district, janpad, scheme, budget)
3. Click "Save Bridge"

### Recording Expenses
1. Click "Add Expense" in sidebar
2. Enter bridge code and financial year
3. Input monthly expenses (April, May, June, etc.)
4. Click "Add Expense"

### District Search
1. Click "District Search" in sidebar
2. Enter district name
3. View statistics and list of bridges

### Exporting Data
1. Click "Export Data" button in sidebar
2. Data will download as CSV by default
3. For JSON: Navigate to `/export?format=json`

## 🐛 Troubleshooting

### Database Connection Issues
- Verify Supabase URL and API key in `.env`
- Check if database schema has been run
- Ensure Supabase project is active

### Port Already in Use
```bash
# Change PORT in .env file
PORT=3001
```

### Module Not Found
```bash
# Reinstall dependencies
rm -rf node_modules
npm install
```

## 📈 Future Enhancements

- [ ] User authentication and authorization
- [ ] Role-based access control (Admin, Viewer)
- [ ] Advanced analytics and charts
- [ ] PDF report generation
- [ ] Email notifications for delayed projects
- [ ] Mobile application
- [ ] Multi-language support

## 📄 License

MIT License - feel free to use for your projects!

## 🤝 Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## 📧 Support

For issues and questions, please open an issue in the repository.

---

**Built with ❤️ for better bridge infrastructure management**
