#!/bin/bash

# ============================================================================
# Database Sync Script for BalancedBite
# Syncs between web (IndexedDB export) and local SQLite file
# ============================================================================

DB_FILE="$HOME/balanced_bite_sync.db"

echo "🔄 BalancedBite Database Sync"
echo "============================="
echo ""

# Check if we have a downloaded export
EXPORT_FILE="$HOME/Downloads/balanced_bite.db"

if [ -f "$EXPORT_FILE" ]; then
    echo "✅ Found exported database: $EXPORT_FILE"

    # Check if sync DB exists
    if [ -f "$DB_FILE" ]; then
        echo "📊 Existing sync database found at: $DB_FILE"
        echo ""
        echo "Choose an option:"
        echo "  1) Replace sync DB with new export"
        echo "  2) Keep existing sync DB"
        echo "  3) View differences"
        read -p "Enter choice (1-3): " choice

        case $choice in
            1)
                cp "$EXPORT_FILE" "$DB_FILE"
                echo "✅ Sync database updated!"
                ;;
            2)
                echo "✅ Keeping existing database"
                ;;
            3)
                echo ""
                echo "━━━ EXPORT FILE ━━━"
                sqlite3 "$EXPORT_FILE" "SELECT 'Favorites: ' || COUNT(*) FROM favorites; SELECT 'Meal Plans: ' || COUNT(*) FROM meal_plans; SELECT 'Grocery Items: ' || COUNT(*) FROM grocery_items;"
                echo ""
                echo "━━━ SYNC FILE ━━━"
                sqlite3 "$DB_FILE" "SELECT 'Favorites: ' || COUNT(*) FROM favorites; SELECT 'Meal Plans: ' || COUNT(*) FROM meal_plans; SELECT 'Grocery Items: ' || COUNT(*) FROM grocery_items;"
                echo ""
                ;;
        esac
    else
        echo "📥 Creating new sync database..."
        cp "$EXPORT_FILE" "$DB_FILE"
        echo "✅ Sync database created at: $DB_FILE"
    fi
else
    if [ ! -f "$DB_FILE" ]; then
        echo "❌ No database found!"
        echo ""
        echo "📋 To get started:"
        echo "  1. Run your Flutter web app"
        echo "  2. Open: file://$(pwd)/export_web_to_sqlite.html"
        echo "  3. Click 'Export to SQLite'"
        echo "  4. Run this script again"
        exit 1
    fi

    echo "✅ Using existing sync database: $DB_FILE"
fi

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "📊 Database Statistics:"
echo ""

sqlite3 -column -header "$DB_FILE" <<EOF
SELECT 'Favorites' as Table, COUNT(*) as Records FROM favorites
UNION ALL
SELECT 'Meal Plans', COUNT(*) FROM meal_plans
UNION ALL
SELECT 'Grocery Items', COUNT(*) FROM grocery_items;
EOF

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "🎯 What would you like to do?"
echo ""
echo "  1) Open SQLite terminal"
echo "  2) View all favorites"
echo "  3) View all meal plans"
echo "  4) View all grocery items"
echo "  5) Export to CSV"
echo "  6) Show database location"
echo "  q) Quit"
echo ""
read -p "Enter choice: " action

case $action in
    1)
        echo ""
        echo "🗄️  Opening SQLite terminal..."
        echo "   Type .quit to exit"
        echo ""
        sqlite3 -column -header "$DB_FILE"
        ;;
    2)
        echo ""
        sqlite3 -column -header "$DB_FILE" "SELECT * FROM favorites;"
        ;;
    3)
        echo ""
        sqlite3 -column -header "$DB_FILE" "SELECT * FROM meal_plans ORDER BY date;"
        ;;
    4)
        echo ""
        sqlite3 -column -header "$DB_FILE" "SELECT * FROM grocery_items ORDER BY isChecked, name;"
        ;;
    5)
        echo ""
        echo "📤 Exporting to CSV..."
        sqlite3 -csv -header "$DB_FILE" "SELECT * FROM favorites;" > favorites.csv
        sqlite3 -csv -header "$DB_FILE" "SELECT * FROM meal_plans;" > meal_plans.csv
        sqlite3 -csv -header "$DB_FILE" "SELECT * FROM grocery_items;" > grocery_items.csv
        echo "✅ Exported:"
        echo "   - favorites.csv"
        echo "   - meal_plans.csv"
        echo "   - grocery_items.csv"
        ;;
    6)
        echo ""
        echo "📍 Database location:"
        echo "   $DB_FILE"
        echo ""
        echo "💡 You can access it anytime with:"
        echo "   sqlite3 $DB_FILE"
        ;;
    q|Q)
        echo ""
        echo "👋 Goodbye!"
        exit 0
        ;;
    *)
        echo ""
        echo "❌ Invalid choice"
        ;;
esac

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "💡 Quick SQLite Commands:"
echo ""
echo "   sqlite3 $DB_FILE"
echo "   sqlite> .tables"
echo "   sqlite> SELECT * FROM favorites;"
echo "   sqlite> .quit"
echo ""
echo "📚 Full guide: ./SQLITE_CMD_GUIDE.md"
echo ""
