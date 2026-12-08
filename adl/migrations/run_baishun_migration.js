import fs from 'fs';
import path from 'path';
import { fileURLToPath } from 'url';
import mysql from 'mysql2/promise';
import dotenv from 'dotenv';

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);
dotenv.config({ path: path.join(__dirname, '../.env') });

async function runMigration() {
  console.log('🚀 Running BAISHUN Gaming Database Migration...');

  const connection = await mysql.createConnection({
    host: process.env.DB_HOST,
    user: process.env.DB_USER,
    password: process.env.DB_PASSWORD,
    database: process.env.DB_NAME,
    port: process.env.DB_PORT || 3306,
    multipleStatements: true
  });

  try {
    const sqlFilePath = path.join(__dirname, '20261112_baishun_gaming_schema.sql');
    const sqlContent = fs.readFileSync(sqlFilePath, 'utf8');

    await connection.query(sqlContent);
    console.log('✅ BAISHUN Gaming Tables Migration Completed Successfully!');
  } catch (error) {
    console.error('❌ BAISHUN Migration failed:', error.message);
    process.exit(1);
  } finally {
    await connection.end();
    process.exit(0);
  }
}

runMigration();

