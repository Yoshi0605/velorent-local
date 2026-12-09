<div align="center">
<img width="1200" height="475" alt="GHBanner" src="https://ai.google.dev/static/site-assets/images/share-ais-513315318.png" />
</div>

# Run and deploy your AI Studio app

This contains everything you need to run your app locally.

View your app in AI Studio: https://ai.studio/apps/6ba7ad5f-9285-4f69-821c-f6c280e5e25f

## Run Locally (with XAMPP MySQL & Live Sync)

**Prerequisites:** Node.js 22+ and XAMPP (for local MySQL/MariaDB)

1. Start **MySQL** in the XAMPP Control Panel (`127.0.0.1:3306`).
2. Install dependencies:
   `npm install`
3. Create a `.env` file (copy `.env.example`) and enable the XAMPP MySQL block:
   ```env
   MYSQL_HOST=127.0.0.1
   MYSQL_PORT=3306
   MYSQL_USER=root
   MYSQL_PASSWORD=
   MYSQL_DATABASE=velorent
   ```
   *(The `velorent` database and all tables are created automatically on startup. Leave `MYSQL_*` and `TIDB_*` unset if you want the built-in SQLite local store instead.)*
4. Run in development mode (`http://localhost:3000`):
   `npm run dev`
5. Or build and run the production bundle (`http://localhost:3000`):
   `npm run build`
   `npm start`

