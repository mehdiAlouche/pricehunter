import { Knex } from 'knex';

export async function up(knex: Knex): Promise<void> {
  // ============================================
  // STEP 1: Drop old tables (not needed for real-time scraping)
  // ============================================
  console.log('Dropping old tables...');
  
  await knex.schema.dropTableIfExists('price_history');
  await knex.schema.dropTableIfExists('store_prices');
  await knex.schema.dropTableIfExists('products');
  
  console.log('✓ Old tables dropped');
  
  // ============================================
  // STEP 2: Create new tables for scraping app
  // ============================================
  
  // Favorites/Watchlist - Products users want to track
  console.log('Creating favorites table...');
  await knex.schema.createTable('favorites', (table) => {
    table.uuid('id').primary().defaultTo(knex.raw('gen_random_uuid()'));
    table.uuid('user_id').notNullable();
    
    // Product info (snapshot when favorited)
    table.string('product_name', 500).notNullable();
    table.string('product_url', 1000).notNullable();
    table.string('store_name', 100).notNullable();
    
    // Price tracking
    table.decimal('initial_price', 10, 2);
    table.decimal('current_price', 10, 2);
    
    // Metadata
    table.text('image_url');
    table.timestamp('last_checked').defaultTo(knex.fn.now());
    table.timestamps(true, true);
    
    // Foreign key and indexes
    table.foreign('user_id').references('id').inTable('users').onDelete('CASCADE');
    table.unique(['user_id', 'product_url']);
    table.index('user_id');
  });
  console.log('✓ Favorites table created');
  
  // Price Alerts - Notify users when price drops
  console.log('Creating price_alerts table...');
  await knex.schema.createTable('price_alerts', (table) => {
    table.uuid('id').primary().defaultTo(knex.raw('gen_random_uuid()'));
    table.uuid('user_id').notNullable();
    table.uuid('favorite_id');
    
    // Alert configuration
    table.decimal('target_price', 10, 2).notNullable();
    table.string('alert_type', 50).defaultTo('below'); // 'below', 'percentage_drop'
    table.integer('percentage_drop');
    
    // Status
    table.boolean('is_active').defaultTo(true);
    table.boolean('is_triggered').defaultTo(false);
    table.timestamp('triggered_at');
    table.timestamps(true, true);
    
    // Foreign keys and indexes
    table.foreign('user_id').references('id').inTable('users').onDelete('CASCADE');
    table.foreign('favorite_id').references('id').inTable('favorites').onDelete('CASCADE');
    table.index('user_id');
    table.index('is_active');
  });
  console.log('✓ Price alerts table created');
  
  // Price Tracking - Historical prices for favorited products only
  console.log('Creating price_tracking table...');
  await knex.schema.createTable('price_tracking', (table) => {
    table.uuid('id').primary().defaultTo(knex.raw('gen_random_uuid()'));
    table.uuid('favorite_id').notNullable();
    
    // Price snapshot
    table.decimal('price', 10, 2).notNullable();
    table.string('store_name', 100).notNullable();
    table.boolean('availability').defaultTo(true);
    
    // When recorded
    table.timestamp('recorded_at').defaultTo(knex.fn.now());
    
    // Source
    table.string('scraped_from', 500);
    
    // Foreign key and index
    table.foreign('favorite_id').references('id').inTable('favorites').onDelete('CASCADE');
    table.index(['favorite_id', 'recorded_at']);
  });
  console.log('✓ Price tracking table created');
  
  // Search History - Analytics and user search history
  console.log('Creating search_history table...');
  await knex.schema.createTable('search_history', (table) => {
    table.uuid('id').primary().defaultTo(knex.raw('gen_random_uuid()'));
    table.uuid('user_id');
    
    // Search details
    table.string('search_query', 500).notNullable();
    table.jsonb('filters');
    table.integer('results_count');
    
    // Performance metrics
    table.integer('search_time_ms');
    table.specificType('stores_searched', 'text[]');
    
    // Metadata
    table.timestamp('searched_at').defaultTo(knex.fn.now());
    table.string('ip_address', 45);
    table.text('user_agent');
    
    // Foreign key and indexes
    table.foreign('user_id').references('id').inTable('users').onDelete('SET NULL');
    table.index('user_id');
    table.index('searched_at');
  });
  console.log('✓ Search history table created');
  
  console.log('\n✅ Migration complete! Database optimized for real-time scraping.\n');
}

export async function down(knex: Knex): Promise<void> {
  // Reverse the migration
  console.log('Rolling back scraping schema...');
  
  await knex.schema.dropTableIfExists('search_history');
  await knex.schema.dropTableIfExists('price_tracking');
  await knex.schema.dropTableIfExists('price_alerts');
  await knex.schema.dropTableIfExists('favorites');
  
  // Recreate old tables (for rollback only)
  await knex.schema.createTable('products', (table) => {
    table.uuid('id').primary().defaultTo(knex.raw('gen_random_uuid()'));
    table.string('name').notNullable();
    table.text('description');
    table.string('brand');
    table.string('category');
    table.decimal('price', 10, 2);
    table.string('image_url');
    table.string('barcode');
    table.decimal('rating', 3, 2).defaultTo(0);
    table.integer('review_count').defaultTo(0);
    table.timestamps(true, true);
  });
  
  await knex.schema.createTable('store_prices', (table) => {
    table.uuid('id').primary().defaultTo(knex.raw('gen_random_uuid()'));
    table.uuid('product_id').notNullable();
    table.string('store_name').notNullable();
    table.decimal('price', 10, 2).notNullable();
    table.string('url');
    table.boolean('in_stock').defaultTo(true);
    table.timestamp('last_updated').defaultTo(knex.fn.now());
    table.timestamps(true, true);
    table.foreign('product_id').references('id').inTable('products').onDelete('CASCADE');
  });
  
  await knex.schema.createTable('price_history', (table) => {
    table.uuid('id').primary().defaultTo(knex.raw('gen_random_uuid()'));
    table.uuid('product_id').notNullable();
    table.string('store_name').notNullable();
    table.decimal('price', 10, 2).notNullable();
    table.timestamp('recorded_at').defaultTo(knex.fn.now());
    table.timestamps(true, true);
    table.foreign('product_id').references('id').inTable('products').onDelete('CASCADE');
  });
  
  console.log('✓ Rollback complete');
}

