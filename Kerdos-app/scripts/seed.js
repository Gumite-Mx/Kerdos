const { readFile } = require('fs/promises');
const path = require('path');
const { Client } = require('pg');

require('dotenv').config({ path: path.join(__dirname, '..', '.env') });

const dbUrl = process.env.DATABASE_URL;
if (!dbUrl) {
  console.error('❌ DATABASE_URL no definida. Crea un archivo .env basado en .env.example');
  process.exit(1);
}

const sqlFile = path.join(__dirname, '..', 'supabase', 'seed.sql');

function parseSQL(sql) {
  const lines = sql.split('\n');
  const cleaned = lines
    .map(line => line.replace(/--.*$/, '').trim())
    .filter(line => line.length > 0)
    .join('\n');

  return cleaned
    .split(';')
    .map(s => s.trim())
    .filter(s => s.length > 0)
    .map(s => s + ';');
}

async function main() {
  const client = new Client({ connectionString: dbUrl });
  await client.connect();
  console.log('Connected to database');

  const sql = await readFile(sqlFile, 'utf8');
  const statements = parseSQL(sql);

  let success = 0;
  let failed = 0;

  for (let i = 0; i < statements.length; i++) {
    const stmt = statements[i];
    const firstLine = stmt.trim().split('\n')[0].substring(0, 80);

    try {
      await client.query(stmt);
      success++;
      if (firstLine.startsWith('INSERT')) {
        process.stdout.write('✅');
      } else {
        process.stdout.write('·');
      }
    } catch (err) {
      failed++;
      console.log(`\n❌ Statement ${i + 1} failed:`);
      console.log(`  SQL: ${firstLine}`);
      console.log(`  Error: ${err.message.substring(0, 120)}`);
    }
  }

  console.log(`\n\nResults: ${success} successful, ${failed} failed`);
  await client.end();
}

main().catch(console.error);
