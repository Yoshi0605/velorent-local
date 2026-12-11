import dotenv from 'dotenv';
import mysql from 'mysql2/promise';
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import {
  hasTiDBConfig,
  MYSQL_SCHEMA_STATEMENTS,
  resolveMysqlPoolOptions,
} from '../server/db.ts';

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);
const rootDir = path.resolve(__dirname, '..');

dotenv.config({ path: path.resolve(rootDir, '.env') });
dotenv.config({ path: path.resolve(rootDir, '.env.local'), override: true });

const TABLES_IN_INSERT_ORDER = [
  'users',
  'vehicles',
  'reservations',
  'payments',
  'feedbacks',
  'notifications',
  'sessions',
] as const;

async function main() {
  if (!hasTiDBConfig()) {
    console.error(
      '\nMissing TiDB Cloud credentials in .env (TIDB_HOST, TIDB_PORT, TIDB_USER, TIDB_PASSWORD, TIDB_DATABASE or TIDB_URL).\n' +
        'Add your TiDB Cloud variables to .env first, then re-run: npm run sync:xampp\n',
    );
    process.exit(1);
  }

  // Resolve TiDB source options
  delete process.env.VELORENT_FORCE_XAMPP;
  const tidbOpts = resolveMysqlPoolOptions();

  // Resolve XAMPP destination options
  process.env.VELORENT_FORCE_XAMPP = '1';
  const xamppOpts = resolveMysqlPoolOptions();

  console.log(
    `1/4 Connecting to TiDB Cloud (${tidbOpts.host}:${tidbOpts.port}/${tidbOpts.database})...`,
  );
  const tidbConn = await mysql.createConnection({
    host: tidbOpts.host,
    port: tidbOpts.port,
    user: tidbOpts.user,
    password: tidbOpts.password,
    database: tidbOpts.database,
    ssl: tidbOpts.ssl,
  });

  console.log(
    `2/4 Connecting to XAMPP MySQL (${xamppOpts.host}:${xamppOpts.port}/${xamppOpts.database})...`,
  );
  let xamppConn: mysql.Connection;
  try {
    xamppConn = await mysql.createConnection({
      host: xamppOpts.host,
      port: xamppOpts.port,
      user: xamppOpts.user,
      password: xamppOpts.password,
      ssl: xamppOpts.ssl,
    });
  } catch (err) {
    await tidbConn.end();
    const code = (err as { code?: string })?.code;
    if (code === 'ECONNREFUSED') {
      console.error(
        '\nCould not connect to XAMPP MySQL on ' +
          `${xamppOpts.host}:${xamppOpts.port}. Open XAMPP Control Panel and start MySQL first.\n`,
      );
    }
    throw err;
  }

  try {
    const safeXamppDb = xamppOpts.database.replace(/`/g, '');
    await xamppConn.query(
      `CREATE DATABASE IF NOT EXISTS \`${safeXamppDb}\` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci`,
    );
    await xamppConn.changeUser({ database: safeXamppDb });

    for (const stmt of MYSQL_SCHEMA_STATEMENTS) {
      await xamppConn.query(stmt);
    }

    console.log('3/4 Reading live data from TiDB Cloud...');
    const tableRows = new Map<string, Array<Record<string, unknown>>>();

    for (const table of TABLES_IN_INSERT_ORDER) {
      try {
        const [rows] = await tidbConn.query(`SELECT * FROM \`${table}\``);
        tableRows.set(table, rows as Array<Record<string, unknown>>);
      } catch (err) {
        const code = (err as { code?: string })?.code;
        if (code === 'ER_NO_SUCH_TABLE') {
          tableRows.set(table, []);
        } else {
          throw err;
        }
      }
    }

    const backupPath = path.resolve(__dirname, 'velorent-backup.sql');
    const sqlDumpLines: string[] = [
      `-- VeloRent Backup exported from TiDB Cloud on ${new Date().toISOString()}`,
      `CREATE DATABASE IF NOT EXISTS \`${safeXamppDb}\` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;`,
      `USE \`${safeXamppDb}\`;`,
      'SET FOREIGN_KEY_CHECKS = 0;',
      '',
      ...MYSQL_SCHEMA_STATEMENTS.map((s) => `${s};`),
      '',
    ];

    console.log('4/4 Syncing tables directly into XAMPP MySQL and saving SQL backup...');
    await xamppConn.query('SET FOREIGN_KEY_CHECKS = 0');
    await xamppConn.beginTransaction();

    try {
      for (const table of [...TABLES_IN_INSERT_ORDER].reverse()) {
        await xamppConn.query(`DELETE FROM \`${table}\``);
        sqlDumpLines.push(`DELETE FROM \`${table}\`;`);
      }
      sqlDumpLines.push('');

      for (const table of TABLES_IN_INSERT_ORDER) {
        const rows = tableRows.get(table) ?? [];
        if (rows.length === 0) continue;

        const columns = Object.keys(rows[0]);
        const colList = columns.map((c) => `\`${c}\``).join(', ');
        const placeholders = columns.map(() => '?').join(', ');
        const insertSql = `INSERT INTO \`${table}\` (${colList}) VALUES (${placeholders})`;

        for (const row of rows) {
          const values = columns.map((c) => row[c]);
          await xamppConn.query(insertSql, values);
          sqlDumpLines.push(mysql.format(insertSql, values as unknown as string[]) + ';');
        }
        sqlDumpLines.push('');
      }

      await xamppConn.commit();
    } catch (err) {
      await xamppConn.rollback();
      throw err;
    } finally {
      await xamppConn.query('SET FOREIGN_KEY_CHECKS = 1');
    }

    sqlDumpLines.push('SET FOREIGN_KEY_CHECKS = 1;', '');
    fs.writeFileSync(backupPath, sqlDumpLines.join('\n'), 'utf8');

    console.log('\nSync complete! Summary:');
    for (const table of TABLES_IN_INSERT_ORDER) {
      const count = tableRows.get(table)?.length ?? 0;
      console.log(`  - ${table}: ${count} row(s)`);
    }
    console.log(`\nBackup saved to: xampp/velorent-backup.sql`);
    console.log('To run completely offline with XAMPP, run: npm run dev:xampp\n');
  } finally {
    await tidbConn.end();
    await xamppConn.end();
  }
}

main().catch((err) => {
  console.error('\nSync failed:', err instanceof Error ? err.message : err);
  process.exit(1);
});
