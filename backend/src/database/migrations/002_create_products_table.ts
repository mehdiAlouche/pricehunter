import { Knex } from 'knex';

export async function up(knex: Knex): Promise<void> {
  return knex.schema.createTable('products', (table) => {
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
    
    table.index('name');
    table.index('category');
    table.index('brand');
    table.index('barcode');
  });
}

export async function down(knex: Knex): Promise<void> {
  return knex.schema.dropTableIfExists('products');
}

