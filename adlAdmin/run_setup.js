import fs from 'fs';
import pool from './src/config/db.js';

async function runSetup() {
  try {
    const sql = fs.readFileSync('./setup_test_credentials.sql', 'utf8');

    // Split by semicolon and filter out empty statements
    const statements = sql.split(';').filter(stmt => stmt.trim().length > 0);

    for (const statement of statements) {
      if (statement.trim()) {
        console.log('Executing:', statement.trim().substring(0, 50) + '...');
        await pool.query(statement.trim());
      }
    }

    console.log('✅ Test credentials setup completed successfully!');
  } catch (error) {
    console.error('❌ Error setting up test credentials:', error);
  } finally {
    process.exit();
  }
}

runSetup();