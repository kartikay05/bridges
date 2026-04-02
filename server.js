import express from 'express';
import cors from 'cors';
import dotenv from 'dotenv';
import { createClient } from '@supabase/supabase-js';
import { Parser } from 'json2csv';
import path from 'path';
import { fileURLToPath } from 'url';

// ES Module __dirname fix
const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);

dotenv.config();

const app = express();
const PORT = process.env.PORT || 3000;

// Middleware
app.use(cors());
app.use(express.json());
app.use(express.static('public'));

// Initialize Supabase client
const supabase = createClient(
  process.env.SUPABASE_URL,
  process.env.SUPABASE_ANON_KEY
);

// ============================================
// API ENDPOINTS
// ============================================

// Health check
app.get('/health', (req, res) => {
  res.json({ status: 'ok', message: 'BridgeFlow API is running' });
});

// Get all bridges
app.get('/bridges', async (req, res) => {
  try {
    const { data, error } = await supabase
      .from('bridges')
      .select('*')
      .order('created_at', { ascending: false });

    if (error) throw error;
    res.json(data || []);
  } catch (error) {
    console.error('Error fetching bridges:', error);
    res.status(500).json({ error: error.message });
  }
});

// Get delayed bridges (bridges with delayed status)
app.get('/delayed', async (req, res) => {
  try {
    const { data, error } = await supabase
      .from('bridges')
      .select('*')
      .eq('is_delayed', true);

    if (error) throw error;
    res.json(data || []);
  } catch (error) {
    console.error('Error fetching delayed bridges:', error);
    res.status(500).json({ error: error.message });
  }
});

// Add new bridge
app.post('/addBridge', async (req, res) => {
  try {
    const { code, district, janpad, scheme, budget } = req.body;

    // Validate required fields
    if (!code || !district || !janpad || !scheme || !budget) {
      return res.status(400).json({ error: 'All fields are required' });
    }

    const bridgeData = {
      code: code.trim(),
      district: district.trim(),
      janpad: janpad.trim(),
      scheme: scheme.trim(),
      initial_budget: parseFloat(budget),
      revised_budget: 0,
      is_delayed: false
    };

    const { data, error } = await supabase
      .from('bridges')
      .insert([bridgeData])
      .select();

    if (error) {
      if (error.code === '23505') { // Unique constraint violation
        return res.status(400).json({ error: 'Bridge code already exists' });
      }
      throw error;
    }

    res.status(201).json({ message: 'Bridge added successfully', data });
  } catch (error) {
    console.error('Error adding bridge:', error);
    res.status(500).json({ error: error.message });
  }
});

// Delete bridge
app.delete('/deleteBridge/:code', async (req, res) => {
  try {
    const { code } = req.params;

    // First delete related expenses
    await supabase
      .from('expenses')
      .delete()
      .eq('bridge_code', code);

    // Then delete the bridge
    const { error } = await supabase
      .from('bridges')
      .delete()
      .eq('code', code);

    if (error) throw error;

    res.json({ message: 'Bridge deleted successfully' });
  } catch (error) {
    console.error('Error deleting bridge:', error);
    res.status(500).json({ error: error.message });
  }
});

// Add expense
app.post('/addExpense', async (req, res) => {
  try {
    const { code, year, april, may, june } = req.body;

    if (!code || !year) {
      return res.status(400).json({ error: 'Bridge code and year are required' });
    }

    // Check if bridge exists
    const { data: bridge } = await supabase
      .from('bridges')
      .select('code')
      .eq('code', code)
      .single();

    if (!bridge) {
      return res.status(404).json({ error: 'Bridge not found' });
    }

    const expenseData = {
      bridge_code: code.trim(),
      financial_year: year.trim(),
      april: parseFloat(april) || 0,
      may: parseFloat(may) || 0,
      june: parseFloat(june) || 0,
      july: 0,
      august: 0,
      september: 0,
      october: 0,
      november: 0,
      december: 0,
      january: 0,
      february: 0,
      march: 0
    };

    const { data, error } = await supabase
      .from('expenses')
      .insert([expenseData])
      .select();

    if (error) throw error;

    res.status(201).json({ message: 'Expense added successfully', data });
  } catch (error) {
    console.error('Error adding expense:', error);
    res.status(500).json({ error: error.message });
  }
});

// Get district statistics
app.get('/district/:name', async (req, res) => {
  try {
    const districtName = req.params.name;

    // Get all bridges in the district
    const { data: bridges, error: bridgeError } = await supabase
      .from('bridges')
      .select('*')
      .ilike('district', `%${districtName}%`);

    if (bridgeError) throw bridgeError;

    if (!bridges || bridges.length === 0) {
      return res.json({ message: 'No bridges found for this district' });
    }

    // Get expenses for these bridges
    const bridgeCodes = bridges.map(b => b.code);
    const { data: expenses, error: expenseError } = await supabase
      .from('expenses')
      .select('*')
      .in('bridge_code', bridgeCodes);

    if (expenseError) throw expenseError;

    // Calculate statistics
    let totalBudget = 0;
    let totalSpent = 0;

    bridges.forEach(bridge => {
      const budget = bridge.revised_budget > 0 ? bridge.revised_budget : bridge.initial_budget;
      totalBudget += budget;
    });

    if (expenses) {
      expenses.forEach(expense => {
        const monthlyTotal = (
          (expense.april || 0) + (expense.may || 0) + (expense.june || 0) +
          (expense.july || 0) + (expense.august || 0) + (expense.september || 0) +
          (expense.october || 0) + (expense.november || 0) + (expense.december || 0) +
          (expense.january || 0) + (expense.february || 0) + (expense.march || 0)
        );
        totalSpent += monthlyTotal;
      });
    }

    const remaining = totalBudget - totalSpent;
    const percent = totalBudget > 0 ? ((totalSpent / totalBudget) * 100).toFixed(2) : 0;

    res.json({
      district: bridges[0].district,
      total_bridges: bridges.length,
      total_budget: totalBudget,
      total_spent: totalSpent,
      remaining: remaining,
      percent: percent,
      bridges: bridges
    });
  } catch (error) {
    console.error('Error fetching district data:', error);
    res.status(500).json({ error: error.message });
  }
});

// Export data endpoint
app.get('/export', async (req, res) => {
  try {
    const format = req.query.format || 'csv'; // csv or json

    // Fetch all bridges with their expenses
    const { data: bridges, error: bridgeError } = await supabase
      .from('bridges')
      .select('*');

    if (bridgeError) throw bridgeError;

    const { data: expenses, error: expenseError } = await supabase
      .from('expenses')
      .select('*');

    if (expenseError) throw expenseError;

    // Merge data
    const exportData = bridges.map(bridge => {
      const bridgeExpenses = expenses.filter(e => e.bridge_code === bridge.code);
      
      let totalExpense = 0;
      bridgeExpenses.forEach(expense => {
        totalExpense += (
          (expense.april || 0) + (expense.may || 0) + (expense.june || 0) +
          (expense.july || 0) + (expense.august || 0) + (expense.september || 0) +
          (expense.october || 0) + (expense.november || 0) + (expense.december || 0) +
          (expense.january || 0) + (expense.february || 0) + (expense.march || 0)
        );
      });

      const budget = bridge.revised_budget > 0 ? bridge.revised_budget : bridge.initial_budget;
      const remaining = budget - totalExpense;
      const utilizationPercent = budget > 0 ? ((totalExpense / budget) * 100).toFixed(2) : 0;

      return {
        code: bridge.code,
        district: bridge.district,
        janpad: bridge.janpad,
        scheme: bridge.scheme,
        initial_budget: bridge.initial_budget,
        revised_budget: bridge.revised_budget,
        current_budget: budget,
        total_expense: totalExpense,
        remaining_budget: remaining,
        utilization_percent: utilizationPercent,
        is_delayed: bridge.is_delayed ? 'Yes' : 'No',
        created_at: bridge.created_at
      };
    });

    if (format === 'json') {
      res.setHeader('Content-Type', 'application/json');
      res.setHeader('Content-Disposition', 'attachment; filename=bridges_export.json');
      return res.json(exportData);
    }

    // CSV Export
    const parser = new Parser({
      fields: [
        'code', 'district', 'janpad', 'scheme', 
        'initial_budget', 'revised_budget', 'current_budget',
        'total_expense', 'remaining_budget', 'utilization_percent',
        'is_delayed', 'created_at'
      ]
    });

    const csv = parser.parse(exportData);
    
    res.setHeader('Content-Type', 'text/csv');
    res.setHeader('Content-Disposition', 'attachment; filename=bridges_export.csv');
    res.send(csv);

  } catch (error) {
    console.error('Error exporting data:', error);
    res.status(500).json({ error: error.message });
  }
});

// Serve index.html for all other routes (SPA support)
app.get('*', (req, res) => {
  res.sendFile(path.join(__dirname, 'public', 'index.html'));
});

// Start server
app.listen(PORT, () => {
  console.log(`🚀 BridgeFlow server running on http://localhost:${PORT}`);
  console.log(`📊 Environment: ${process.env.NODE_ENV || 'development'}`);
});

export default app;
