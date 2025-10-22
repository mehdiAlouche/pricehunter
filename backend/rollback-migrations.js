// Script to rollback database migrations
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
  },
  migrations: {
    directory: './dist/database/migrations',
    extension: 'js'
  }
});

async function rollbackMigrations() {
  try {
    console.log('\n⏪ Rolling back last migration batch...\n');
    
    const [batch, migrationsList] = await db.migrate.rollback();
    
    if (migrationsList.length === 0) {
      console.log('✓ Already at the base migration');
    } else {
      console.log(`✓ Batch ${batch} rolled back!`);
      console.log('✓ Migrations rolled back:');
      migrationsList.forEach(migration => {
        console.log(`  - ${migration}`);
      });
    }
    
    console.log('\n🎉 Rollback complete!\n');
    
  } catch (error) {
    console.error('❌ Rollback failed:', error);
    process.exit(1);
  } finally {
    await db.destroy();
  }
}

rollbackMigrations();

