# VeloRent

Metro Manila peer-to-peer vehicle rental platform with real-time availability, optional driver booking, payment proof verification, and owner portal management.

## Run Locally (Zero-Config SQLite)

1. Install dependencies:
   ```bash
   npm install
   ```
2. Start the server:
   ```bash
   npm run dev
   ```
3. Open `http://localhost:3000`.

## Run Locally with XAMPP (MySQL / MariaDB)

1. Open **XAMPP Control Panel** and start **MySQL** (port `3306`).
2. Start VeloRent in XAMPP mode:
   ```bash
   npm run dev:xampp
   ```
   The server automatically connects to `127.0.0.1:3306` (`root` / empty password) and creates the `velorent` database and tables. You can also import `xampp/velorent.sql` via phpMyAdmin or customize credentials using `xampp/.env.xampp` (see `xampp/README.md`).
