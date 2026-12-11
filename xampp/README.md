# Running VeloRent on Localhost with XAMPP

## Prerequisites
- **XAMPP** (with **MySQL** running; start **Apache** too if you want phpMyAdmin)
- **Node.js 20+** (Node 22 recommended)

## Quick Start

1. Open **XAMPP Control Panel** and click **Start** next to **MySQL** (default port `3306`, user `root`, empty password).
   - Optional: Start **Apache** and open `http://localhost/phpmyadmin` if you want to inspect the `velorent` database or import `xampp/velorent.sql` manually. (The server also creates the `velorent` database and all tables automatically on startup.)
2. Run the app in XAMPP mode from the project root:
   ```bash
   npm install
   npm run dev:xampp
   ```
   - On Windows, you can also double-click `xampp/start-xampp.bat`.
   - On macOS/Linux, you can run `bash xampp/start-xampp.sh`.
3. Open **http://localhost:3000** in your browser.

## Sync Existing TiDB Cloud Data Directly into XAMPP (Offline Backup)
If you already have cars, users, and bookings on your Vercel / TiDB Cloud deployment and want an offline copy in XAMPP for a presentation:
1. Make sure your `TIDB_*` variables are in `.env` and **MySQL** is running in XAMPP.
2. Run:
   ```bash
   npm run sync:xampp
   ```
   This exports a local backup file (`xampp/velorent-backup.sql`) **and** copies every table directly into your local XAMPP `velorent` database.
3. Run `npm run dev:xampp` to use the synced data completely offline.

## Customizing XAMPP Credentials (Optional)
If your XAMPP MySQL uses a non-default port, password, or database name:
1. Copy `xampp/.env.xampp` to `.env` in the project root.
2. Edit `MYSQL_PORT`, `MYSQL_USER`, `MYSQL_PASSWORD`, or `MYSQL_DATABASE`.
3. Run `npm run dev`.
