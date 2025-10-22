// Script to check database tables and their structure
require('dotenv').config();
const knex = require('knex');

const db = knex({
  client: 'pg',
  connection: {
    host: process.env.DB_HOST || 'localhost',
    port: parseInt(process.env.DB_PORT || '5432'),
    database: process.env.DB_NAME || 'pricehunter',
    user: process.env.DB_USER || 'postgres',
    password: process.env.DB_PASSWORD || 'your_password',
  }
});

async function checkDatabase() {
  try {
    console.log('\n=== Connecting to Database ===');
    console.log(`Database: ${process.env.DB_NAME || 'pricehunter'}`);
    console.log(`Host: ${process.env.DB_HOST || 'localhost'}:${process.env.DB_PORT || '5432'}`);
    
    // Test connection
    await db.raw('SELECT 1');
    console.log('✓ Connected successfully!\n');

    // Get all tables
    console.log('=== Tables in Database ===');
    const tables = await db.raw(`
      SELECT table_name 
      FROM information_schema.tables 
      WHERE table_schema = 'public' 
      ORDER BY table_name;
    `);

    if (tables.rows.length === 0) {
      console.log('No tables found in the database.');
    } else {
      console.log(`Found ${tables.rows.length} table(s):\n`);
      
      for (const table of tables.rows) {
        const tableName = table.table_name;
        console.log(`\n📋 Table: ${tableName}`);
        console.log('─'.repeat(50));
        
        // Get columns for each table
        const columns = await db.raw(`
          SELECT 
            column_name, 
            data_type, 
            character_maximum_length,
            is_nullable,
            column_default
          FROM information_schema.columns 
          WHERE table_name = ? 
          ORDER BY ordinal_position;
        `, [tableName]);
        
        // Get row count
        const countResult = await db.raw(`SELECT COUNT(*) as count FROM ${tableName}`);
        const rowCount = countResult.rows[0].count;
        
        console.log(`Columns: ${columns.rows.length}`);
        console.log(`Rows: ${rowCount}\n`);
        
        columns.rows.forEach(col => {
          const nullable = col.is_nullable === 'YES' ? 'NULL' : 'NOT NULL';
          const maxLength = col.character_maximum_length ? `(${col.character_maximum_length})` : '';
          const defaultVal = col.column_default ? ` DEFAULT ${col.column_default}` : '';
          console.log(`  - ${col.column_name}: ${col.data_type}${maxLength} ${nullable}${defaultVal}`);
        });
      }
    }

    console.log('\n=== Database Check Complete ===\n');
    
  } catch (error) {
    console.error('❌ Error:', error.message);
    if (error.code === 'ECONNREFUSED') {
      console.error('\n⚠️  Could not connect to database. Is PostgreSQL running?');
      console.error(`   Check connection: ${process.env.DB_HOST || 'localhost'}:${process.env.DB_PORT || '5432'}`);
    }
  } finally {
    await db.destroy();
  }
}

checkDatabase();

