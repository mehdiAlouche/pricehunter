// Script to run database migrations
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
    extension: 'js',
    loadExtensions: ['.js']
  }
});

async function runMigrations() {
  try {
    console.log('\n🔄 Running database migrations...\n');
    
    // Run all pending migrations
    const [batch, migrationsList] = await db.migrate.latest();
    
    if (migrationsList.length === 0) {
      console.log('✓ Database is already up to date!');
    } else {
      console.log(`✓ Batch ${batch} completed!`);
      console.log('✓ Migrations run:');
      migrationsList.forEach(migration => {
        console.log(`  - ${migration}`);
      });
    }
    
    console.log('\n🎉 Migration complete!\n');
    
  } catch (error) {
    console.error('❌ Migration failed:', error);
    process.exit(1);
  } finally {
    await db.destroy();
  }
}

runMigrations();

