# 🔄 Database Sync Guide

Complete guide to syncing your BalancedBite database and accessing it with `sqlite3` command.

---

## 🎯 Quick Start (3 Steps)

### Step 1: Export from Web App

Your web app is running. Now export the database:

```bash
# Open the export tool
open export_web_to_sqlite.html
```

Or manually visit: `file:///Users/marcuspham/Desktop/mobileapp/project1/export_web_to_sqlite.html`

**Click "Export to SQLite"** - downloads `balanced_bite.db` to ~/Downloads

---

### Step 2: Sync the Database

```bash
# Run the sync script
./sync_db.sh
```

This will:
- Copy the exported database to a persistent location (`~/balanced_bite_sync.db`)
- Keep it synced between web exports
- Give you a menu of options

---

### Step 3: Use SQLite

```bash
# Open SQLite terminal on synced database
sqlite3 ~/balanced_bite_sync.db
```

Now you can run SQL commands!

---

## 📋 Complete Sync Workflow

### 1. Make Changes in Web App

```bash
# Your app is already running in Chrome
# Add favorites, meal plans, grocery items, etc.
```

### 2. Export Database

**Option A - Use Export Tool (Recommended):**
```bash
open export_web_to_sqlite.html
# Click "Export to SQLite"
```

**Option B - Console Method:**
```javascript
// In Chrome DevTools Console (F12)
// Paste the export function from export_web_to_sqlite.html
exportToSQLite()
```

### 3. Sync to Persistent Location

```bash
./sync_db.sh
```

Choose option 1 to update with latest export.

### 4. Query with SQLite

```bash
# Open database
sqlite3 ~/balanced_bite_sync.db

# Set formatting
.mode column
.headers on

# View data
SELECT * FROM favorites;
SELECT * FROM meal_plans;
SELECT * FROM grocery_items;

# Exit
.quit
```

---

## 🔄 Bidirectional Sync

### Web → SQLite (Export)

1. Run web app
2. Export via [export_web_to_sqlite.html](export_web_to_sqlite.html)
3. Run `./sync_db.sh`
4. Query with `sqlite3 ~/balanced_bite_sync.db`

### SQLite → Web (Import)

Coming soon! For now, use the web app as the primary source.

---

## 📊 Database Locations

| Platform | Location | Format |
|----------|----------|--------|
| **Web** | IndexedDB in browser | IndexedDB (not a file) |
| **Export** | ~/Downloads/balanced_bite.db | SQLite file |
| **Sync** | ~/balanced_bite_sync.db | SQLite file (persistent) |
| **macOS** (if working) | ~/Library/Containers/.../balanced_bite.db | SQLite file |

---

## 🛠️ Sync Script Options

When you run `./sync_db.sh`, you get these options:

```
1) Open SQLite terminal          → Interactive SQL prompt
2) View all favorites            → Quick table view
3) View all meal plans           → Quick table view
4) View all grocery items        → Quick table view
5) Export to CSV                 → Export all tables to CSV
6) Show database location        → Show file path
q) Quit                          → Exit script
```

---

## 💡 Common Workflows

### Daily Workflow

```bash
# 1. Use your web app (already running in Chrome)
# 2. When done, export
open export_web_to_sqlite.html    # Click export button

# 3. Sync
./sync_db.sh                      # Choose option 1

# 4. Query
sqlite3 ~/balanced_bite_sync.db
```

### Quick Query Without Sync

```bash
# Query the latest export directly
sqlite3 ~/Downloads/balanced_bite.db "SELECT * FROM favorites;"
```

### Permanent SQLite Access

```bash
# Create alias in ~/.zshrc or ~/.bash_profile
echo 'alias bbdb="sqlite3 ~/balanced_bite_sync.db"' >> ~/.zshrc
source ~/.zshrc

# Now you can just type:
bbdb
```

---

## 📈 Checking Sync Status

### Compare Export vs Sync

```bash
# Run sync script
./sync_db.sh

# Choose option 3 (View differences)
# Shows record counts in both databases
```

### Manual Comparison

```bash
# Check export
sqlite3 ~/Downloads/balanced_bite.db "SELECT COUNT(*) FROM favorites;"

# Check sync
sqlite3 ~/balanced_bite_sync.db "SELECT COUNT(*) FROM favorites;"
```

---

## 🎨 Advanced SQLite Usage

### Pretty Output

```bash
sqlite3 -column -header ~/balanced_bite_sync.db "SELECT * FROM favorites;"
```

### JSON Output

```bash
sqlite3 -json ~/balanced_bite_sync.db "SELECT * FROM favorites;"
```

### CSV Export

```bash
sqlite3 -csv -header ~/balanced_bite_sync.db "SELECT * FROM favorites;" > favorites.csv
```

### Batch Queries

```bash
sqlite3 ~/balanced_bite_sync.db <<EOF
.mode column
.headers on
SELECT 'Favorites: ' || COUNT(*) FROM favorites;
SELECT 'Meal Plans: ' || COUNT(*) FROM meal_plans;
SELECT 'Grocery Items: ' || COUNT(*) FROM grocery_items;
EOF
```

---

## 🔧 Automation Scripts

### Auto-Sync on Export

Create `~/watch_exports.sh`:

```bash
#!/bin/bash
# Watch for new exports and auto-sync

DB_DIR="$HOME/Downloads"
SYNC_FILE="$HOME/balanced_bite_sync.db"

while true; do
    LATEST=$(ls -t "$DB_DIR"/balanced_bite*.db 2>/dev/null | head -1)

    if [ -n "$LATEST" ]; then
        # Check if it's newer than sync file
        if [ "$LATEST" -nt "$SYNC_FILE" ]; then
            echo "🔄 New export detected, syncing..."
            cp "$LATEST" "$SYNC_FILE"
            echo "✅ Synced at $(date)"
        fi
    fi

    sleep 5
done
```

### Daily Backup

Add to crontab:

```bash
# Backup sync database daily at 2 AM
0 2 * * * cp ~/balanced_bite_sync.db ~/balanced_bite_backup_$(date +\%Y\%m\%d).db
```

---

## 🐛 Troubleshooting

### Export Button Doesn't Work

1. Make sure web app is running
2. Open Chrome DevTools (F12) → Console
3. Look for errors
4. Try refreshing the page

### Sync File Not Updating

```bash
# Check file timestamps
ls -la ~/Downloads/balanced_bite.db
ls -la ~/balanced_bite_sync.db

# Manually copy if needed
cp ~/Downloads/balanced_bite.db ~/balanced_bite_sync.db
```

### SQLite Command Not Found

```bash
# Install SQLite (macOS has it built-in usually)
which sqlite3

# If not found:
brew install sqlite3
```

### Database Locked

```bash
# Close all SQLite sessions
# Then try again

# Or open in read-only mode
sqlite3 -readonly ~/balanced_bite_sync.db
```

---

## 📚 Related Documentation

- **[SQLITE_CMD_GUIDE.md](SQLITE_CMD_GUIDE.md)** - Complete SQLite command reference
- **[export_web_to_sqlite.html](export_web_to_sqlite.html)** - Web export tool
- **[sync_db.sh](sync_db.sh)** - Sync script
- **[database_schema.sql](database_schema.sql)** - Database schema
- **[README_DATABASE.md](README_DATABASE.md)** - Main database docs

---

## ✅ Summary

**Your sync workflow:**

1. **Use app** → Add data in Chrome
2. **Export** → `open export_web_to_sqlite.html` → Click button
3. **Sync** → `./sync_db.sh` → Choose option 1
4. **Query** → `sqlite3 ~/balanced_bite_sync.db`

**Persistent database location:**
```
~/balanced_bite_sync.db
```

**Quick access:**
```bash
sqlite3 ~/balanced_bite_sync.db
```

---

**You now have a complete sync system!** 🎉

Your data flows: **Web App** → **Export** → **Sync File** → **SQLite Commands**
