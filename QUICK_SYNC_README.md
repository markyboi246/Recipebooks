# 🔄 Quick Sync & SQLite Access

**Get your database synced and use `sqlite3` command in 3 steps!**

---

## ⚡ 3-Step Quick Start

### 1️⃣ Export from Web App

A browser tab just opened with the export tool. **Click the "Export to SQLite" button.**

(If it didn't open, run: `open export_web_to_sqlite.html`)

This downloads `balanced_bite.db` to your Downloads folder.

---

### 2️⃣ Sync the Database

```bash
./sync_db.sh
```

Choose **option 1** to sync with the exported database.

This creates a persistent database at: `~/balanced_bite_sync.db`

---

### 3️⃣ Use SQLite Commands

```bash
sqlite3 ~/balanced_bite_sync.db
```

Now you're in SQLite! Try these:

```sql
-- Show all tables
.tables

-- Pretty formatting
.mode column
.headers on

-- View your data
SELECT * FROM favorites;
SELECT * FROM meal_plans;
SELECT * FROM grocery_items;

-- Exit
.quit
```

---

## 🔁 Regular Workflow

Every time you make changes:

```bash
# 1. Use your web app (add favorites, meal plans, etc.)

# 2. Export
open export_web_to_sqlite.html
# Click "Export to SQLite"

# 3. Sync
./sync_db.sh
# Choose option 1

# 4. Query
sqlite3 ~/balanced_bite_sync.db
```

---

## 📍 Database Locations

- **Web App**: IndexedDB in browser (not a file)
- **Export**: `~/Downloads/balanced_bite.db` (temporary)
- **Sync**: `~/balanced_bite_sync.db` (persistent - USE THIS ONE!)

---

## 💡 Quick Commands

### Open Synced Database
```bash
sqlite3 ~/balanced_bite_sync.db
```

### Quick Query (One-liner)
```bash
sqlite3 -column -header ~/balanced_bite_sync.db "SELECT * FROM favorites;"
```

### Count Records
```bash
sqlite3 ~/balanced_bite_sync.db "SELECT COUNT(*) FROM favorites;"
```

### Create Alias (Add to ~/.zshrc)
```bash
echo 'alias bbdb="sqlite3 ~/balanced_bite_sync.db"' >> ~/.zshrc
source ~/.zshrc

# Now just type:
bbdb
```

---

## 📚 Full Documentation

- **[DATABASE_SYNC_GUIDE.md](DATABASE_SYNC_GUIDE.md)** - Complete sync guide
- **[SQLITE_CMD_GUIDE.md](SQLITE_CMD_GUIDE.md)** - All SQLite commands
- **[sync_db.sh](sync_db.sh)** - Sync script (interactive menu)
- **[export_web_to_sqlite.html](export_web_to_sqlite.html)** - Export tool
- **[database_schema.sql](database_schema.sql)** - Database schema

---

## ✅ What's Working Now

✅ Web app running in Chrome
✅ Database with favorites and meal plans
✅ Export tool ready
✅ Sync script ready
✅ SQLite access ready

---

## 🎯 Your Current Status

Your BalancedBite app is **running in Chrome** right now!

**Current data** (from console logs):
- ❤️ Grilled Salmon Bowl
- ❤️ Chicken Stir-Fry

**Next step**: Click "Export to SQLite" in the browser tab that opened, then run `./sync_db.sh`

---

**That's it!** Your database is synced and you can use `sqlite3` commands! 🎉
