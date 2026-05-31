const { readFile } = require('fs/promises');
const path = require('path');
const { Client } = require('pg');

require('dotenv').config({ path: path.join(__dirname, '..', '.env') });

const dbUrl = process.env.DATABASE_URL;
if (!dbUrl) {
  console.error('❌ DATABASE_URL no definida');
  process.exit(1);
}

const sqlFile = path.resolve(process.argv[2]);
if (!sqlFile) {
  console.error('❌ Uso: node run-sql.js <archivo.sql>');
  process.exit(1);
}

function splitStatements(sql) {
  const statements = [];
  let current = '';
  let inDollar = false;
  let inSingleQuote = false;
  let inLineComment = false;

  for (let i = 0; i < sql.length; i++) {
    const c = sql[i];
    const next = sql[i + 1] || '';

    if (inLineComment) {
      if (c === '\n') inLineComment = false;
      continue;
    }

    if (c === '-' && next === '-' && !inDollar && !inSingleQuote) {
      inLineComment = true;
      continue;
    }

    if (c === "'" && !inDollar) {
      inSingleQuote = !inSingleQuote;
    }

    if (!inDollar && !inSingleQuote && c === '$' && next === '$') {
      inDollar = true;
      current += '$$';
      i++;
      continue;
    } else if (inDollar && !inSingleQuote && c === '$' && next === '$') {
      inDollar = false;
      current += '$$';
      i++;
      continue;
    }

    if (c === ';' && !inDollar && !inSingleQuote && !inLineComment) {
      const trimmed = current.trim();
      if (trimmed.length > 0) {
        statements.push(trimmed + ';');
      }
      current = '';
      continue;
    }

    current += c;
  }

  const trimmed = current.trim();
  if (trimmed.length > 0) {
    statements.push(trimmed);
  }

  return statements;
}

async function main() {
  const client = new Client({ connectionString: dbUrl });
  await client.connect();
  console.log(`Connected to database`);

  const sql = await readFile(sqlFile, 'utf8');
  const statements = splitStatements(sql);

  console.log(`Found ${statements.length} statements`);

  let success = 0;
  let failed = 0;

  for (let i = 0; i < statements.length; i++) {
    const stmt = statements[i];
    const firstLine = stmt.trim().split('\n')[0].substring(0, 80);

    try {
      await client.query(stmt);
      success++;
      process.stdout.write('·');
    } catch (err) {
      failed++;
      console.log(`\n❌ Statement ${i + 1} failed:`);
      console.log(`  SQL: ${firstLine}`);
      console.log(`  Error: ${err.message.substring(0, 200)}`);
    }
  }

  console.log(`\n\nResults: ${success} successful, ${failed} failed`);
  await client.end();
}

main().catch(console.error);
