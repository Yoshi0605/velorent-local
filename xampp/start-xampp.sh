#!/usr/bin/env bash
set -e
cd "$(dirname "$0")/.."

if [ ! -d "node_modules" ]; then
  echo "Installing npm dependencies..."
  npm install
fi

echo "Starting VeloRent on http://localhost:3000 connected to XAMPP MySQL (127.0.0.1:3306/velorent)..."
echo "Make sure MySQL is started in XAMPP!"
npm run dev:xampp
