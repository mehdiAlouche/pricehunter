import { Knex } from 'knex';

export async function up(knex: Knex): Promise<void> {
  // Add API usage tracking table
  console.log('Creating api_usage table...');
  await knex.schema.createTable('api_usage', (table) => {
    table.uuid('id').primary().defaultTo(knex.raw('gen_random_uuid()'));
    table.uuid('user_id');
    
    // API call details
    table.string('query', 500);
    table.string('service', 50).notNullable(); // 'perplexity', 'gemini', etc.
    table.decimal('cost', 10, 6).notNullable(); // Cost in USD
    
    // Results
    table.integer('results_count');
    table.integer('response_time_ms');
    
    // Metadata
    table.timestamp('created_at').defaultTo(knex.fn.now());
    
    // Indexes
    table.foreign('user_id').references('id').inTable('users').onDelete('SET NULL');
    table.index('user_id');
    table.index('service');
    table.index('created_at');
  });
  console.log('✓ API usage table created');
  
  // Create search_cache table for LLM results
  console.log('Creating search_cache table for LLM...');
  await knex.schema.createTable('search_cache', (table) => {
    table.uuid('id').primary().defaultTo(knex.raw('gen_random_uuid()'));
    table.string('search_query', 500).notNullable().unique();
    table.jsonb('filters');
    table.jsonb('results').notNullable();
    table.integer('total_results');
    table.specificType('stores_searched', 'text[]');
    table.timestamp('created_at').defaultTo(knex.fn.now());
    table.timestamp('expires_at').notNullable();
    table.integer('hit_count').defaultTo(0);
    
    table.index('search_query');
    table.index('expires_at');
  });
  console.log('✓ Search cache table created');
}

export async function down(knex: Knex): Promise<void> {
  await knex.schema.dropTableIfExists('api_usage');
}

