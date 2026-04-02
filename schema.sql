-- ============================================
-- BridgeFlow Database Schema for Supabase
-- PostgreSQL Database Setup
-- ============================================

-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- ============================================
-- BRIDGES TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS bridges (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    code VARCHAR(50) UNIQUE NOT NULL,
    district VARCHAR(100) NOT NULL,
    janpad VARCHAR(100) NOT NULL,
    scheme VARCHAR(100) NOT NULL,
    initial_budget DECIMAL(15, 2) NOT NULL DEFAULT 0,
    revised_budget DECIMAL(15, 2) DEFAULT 0,
    is_delayed BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Create index on code for faster lookups
CREATE INDEX idx_bridges_code ON bridges(code);
CREATE INDEX idx_bridges_district ON bridges(district);
CREATE INDEX idx_bridges_is_delayed ON bridges(is_delayed);

-- ============================================
-- EXPENSES TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS expenses (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    bridge_code VARCHAR(50) NOT NULL,
    financial_year VARCHAR(20) NOT NULL,
    april DECIMAL(15, 2) DEFAULT 0,
    may DECIMAL(15, 2) DEFAULT 0,
    june DECIMAL(15, 2) DEFAULT 0,
    july DECIMAL(15, 2) DEFAULT 0,
    august DECIMAL(15, 2) DEFAULT 0,
    september DECIMAL(15, 2) DEFAULT 0,
    october DECIMAL(15, 2) DEFAULT 0,
    november DECIMAL(15, 2) DEFAULT 0,
    december DECIMAL(15, 2) DEFAULT 0,
    january DECIMAL(15, 2) DEFAULT 0,
    february DECIMAL(15, 2) DEFAULT 0,
    march DECIMAL(15, 2) DEFAULT 0,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    
    -- Foreign key constraint
    CONSTRAINT fk_bridge_code 
        FOREIGN KEY (bridge_code) 
        REFERENCES bridges(code) 
        ON DELETE CASCADE,
    
    -- Ensure unique expense record per bridge per year
    CONSTRAINT unique_bridge_year 
        UNIQUE (bridge_code, financial_year)
);

-- Create indexes for faster queries
CREATE INDEX idx_expenses_bridge_code ON expenses(bridge_code);
CREATE INDEX idx_expenses_financial_year ON expenses(financial_year);

-- ============================================
-- TRIGGERS FOR UPDATED_AT
-- ============================================

-- Function to update updated_at timestamp
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ language 'plpgsql';

-- Trigger for bridges table
CREATE TRIGGER update_bridges_updated_at 
    BEFORE UPDATE ON bridges
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

-- Trigger for expenses table
CREATE TRIGGER update_expenses_updated_at 
    BEFORE UPDATE ON expenses
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

-- ============================================
-- USEFUL VIEWS
-- ============================================

-- View for bridges with total expenses
CREATE OR REPLACE VIEW bridges_with_expenses AS
SELECT 
    b.id,
    b.code,
    b.district,
    b.janpad,
    b.scheme,
    b.initial_budget,
    b.revised_budget,
    COALESCE(b.revised_budget, b.initial_budget) as current_budget,
    b.is_delayed,
    b.created_at,
    b.updated_at,
    COALESCE(SUM(
        e.april + e.may + e.june + e.july + e.august + e.september +
        e.october + e.november + e.december + e.january + e.february + e.march
    ), 0) as total_expense,
    COALESCE(b.revised_budget, b.initial_budget) - COALESCE(SUM(
        e.april + e.may + e.june + e.july + e.august + e.september +
        e.october + e.november + e.december + e.january + e.february + e.march
    ), 0) as remaining_budget,
    CASE 
        WHEN COALESCE(b.revised_budget, b.initial_budget) > 0 
        THEN ROUND((COALESCE(SUM(
            e.april + e.may + e.june + e.july + e.august + e.september +
            e.october + e.november + e.december + e.january + e.february + e.march
        ), 0) / COALESCE(b.revised_budget, b.initial_budget)) * 100, 2)
        ELSE 0
    END as utilization_percent
FROM bridges b
LEFT JOIN expenses e ON b.code = e.bridge_code
GROUP BY b.id, b.code, b.district, b.janpad, b.scheme, 
         b.initial_budget, b.revised_budget, b.is_delayed, 
         b.created_at, b.updated_at;

-- ============================================
-- ROW LEVEL SECURITY (RLS) - Optional
-- Uncomment if you want to enable RLS
-- ============================================

-- Enable RLS on tables
-- ALTER TABLE bridges ENABLE ROW LEVEL SECURITY;
-- ALTER TABLE expenses ENABLE ROW LEVEL SECURITY;

-- Create policies (example - adjust based on your auth needs)
-- Allow all authenticated users to read bridges
-- CREATE POLICY "Allow authenticated read access" ON bridges
--     FOR SELECT TO authenticated USING (true);

-- Allow all authenticated users to insert/update/delete bridges
-- CREATE POLICY "Allow authenticated write access" ON bridges
--     FOR ALL TO authenticated USING (true);

-- Similar policies for expenses
-- CREATE POLICY "Allow authenticated read access" ON expenses
--     FOR SELECT TO authenticated USING (true);

-- CREATE POLICY "Allow authenticated write access" ON expenses
--     FOR ALL TO authenticated USING (true);

-- ============================================
-- SAMPLE DATA (Optional - for testing)
-- ============================================

-- Uncomment to insert sample data
/*
INSERT INTO bridges (code, district, janpad, scheme, initial_budget, revised_budget, is_delayed) VALUES
('BR-001', 'Raipur', 'Raipur Urban', 'NABARD', 5000000, 5500000, false),
('BR-002', 'Bilaspur', 'Bilaspur Central', 'PMGSY', 3000000, 0, false),
('BR-003', 'Durg', 'Bhilai', 'State Fund', 7500000, 8000000, true);

INSERT INTO expenses (bridge_code, financial_year, april, may, june, july, august, september) VALUES
('BR-001', '2023-24', 500000, 600000, 550000, 700000, 650000, 600000),
('BR-002', '2023-24', 300000, 350000, 400000, 0, 0, 0),
('BR-003', '2023-24', 800000, 900000, 850000, 950000, 0, 0);
*/

-- ============================================
-- HELPFUL QUERIES
-- ============================================

-- Get total bridges count
-- SELECT COUNT(*) FROM bridges;

-- Get delayed bridges
-- SELECT * FROM bridges WHERE is_delayed = true;

-- Get district-wise statistics
-- SELECT 
--     district,
--     COUNT(*) as bridge_count,
--     SUM(COALESCE(revised_budget, initial_budget)) as total_budget
-- FROM bridges
-- GROUP BY district
-- ORDER BY total_budget DESC;

-- Get bridges with expense summary
-- SELECT * FROM bridges_with_expenses;
