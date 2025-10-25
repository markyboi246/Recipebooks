-- ============================================================================
-- BalancedBite Database Schema
-- SQLite Database for Recipe & Meal Planning App
-- Version: 1.0
-- ============================================================================

-- Drop existing tables (if recreating)
DROP TABLE IF EXISTS favorites;
DROP TABLE IF EXISTS meal_plans;
DROP TABLE IF EXISTS grocery_items;

-- ============================================================================
-- FAVORITES TABLE
-- Stores user's favorite recipes
-- ============================================================================

CREATE TABLE favorites (
    id TEXT PRIMARY KEY,
    recipeId TEXT NOT NULL,
    createdAt TEXT NOT NULL,
    UNIQUE(recipeId)
);

-- Index for faster lookups by recipe ID
CREATE INDEX idx_favorites_recipeId ON favorites(recipeId);

-- ============================================================================
-- MEAL PLANS TABLE
-- Stores weekly meal planning with breakfast, lunch, dinner, and snacks
-- ============================================================================

CREATE TABLE meal_plans (
    id TEXT PRIMARY KEY,
    date TEXT NOT NULL UNIQUE,
    breakfast TEXT,
    lunch TEXT,
    dinner TEXT,
    snack TEXT
);

-- Index for faster date-based queries
CREATE INDEX idx_meal_plans_date ON meal_plans(date);

-- ============================================================================
-- GROCERY ITEMS TABLE
-- Stores shopping list items
-- ============================================================================

CREATE TABLE grocery_items (
    id TEXT PRIMARY KEY,
    name TEXT NOT NULL,
    isChecked INTEGER NOT NULL DEFAULT 0,
    CHECK(isChecked IN (0, 1))
);

-- Index for faster queries on checked status
CREATE INDEX idx_grocery_items_checked ON grocery_items(isChecked);

-- ============================================================================
-- SAMPLE DATA (Optional - for testing)
-- ============================================================================

-- Sample favorites
-- INSERT INTO favorites (id, recipeId, createdAt) VALUES
--     ('fav1', '1', '2025-01-25T10:00:00.000Z'),
--     ('fav2', '4', '2025-01-25T11:00:00.000Z');

-- Sample meal plan
-- INSERT INTO meal_plans (id, date, breakfast, lunch, dinner, snack) VALUES
--     ('plan1', '2025-01-25', '2', '3', '1', '5');

-- Sample grocery items
-- INSERT INTO grocery_items (id, name, isChecked) VALUES
--     ('item1', '2 salmon fillets', 0),
--     ('item2', '1 cup quinoa', 0),
--     ('item3', '2 cups spinach', 1);

-- ============================================================================
-- VERIFICATION QUERIES
-- ============================================================================

-- Count records in each table
-- SELECT 'favorites' as table_name, COUNT(*) as count FROM favorites
-- UNION ALL
-- SELECT 'meal_plans', COUNT(*) FROM meal_plans
-- UNION ALL
-- SELECT 'grocery_items', COUNT(*) FROM grocery_items;

-- View all tables
-- SELECT name FROM sqlite_master WHERE type='table';

-- View all indexes
-- SELECT name FROM sqlite_master WHERE type='index';

-- ============================================================================
-- UTILITY QUERIES
-- ============================================================================

-- Clear all data (keep tables)
-- DELETE FROM favorites;
-- DELETE FROM meal_plans;
-- DELETE FROM grocery_items;

-- Reset auto-increment counters
-- DELETE FROM sqlite_sequence;

-- Vacuum database (optimize storage)
-- VACUUM;
