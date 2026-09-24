const mysql = require('mysql2/promise');
const fs = require('fs');
const path = require('path');

async function testAllMigrations() {
  const conn = await mysql.createConnection({
    host: 'gateway01.ap-southeast-1.prod.aws.tidbcloud.com',
    port: 4000,
    user: '3f2NbV8vWW6DGsq.root',
    password: 'dsdVPJyyEzTDGz6b',
    database: 'sys',
    multipleStatements: true,
    ssl: { minVersion: 'TLSv1.2', rejectUnauthorized: false }
  });

  console.log("1. Resetting database 'pms'...");
  await conn.execute("DROP DATABASE IF EXISTS pms;");
  await conn.execute("CREATE DATABASE pms;");
  await conn.execute("USE pms;");

  const migrationDir = path.join(__dirname, 'src', 'main', 'resources', 'db', 'migration');
  const files = fs.readdirSync(migrationDir)
    .filter(f => f.endsWith('.sql'))
    .sort((a, b) => {
      const vA = parseInt(a.substring(1).split('__')[0], 10);
      const vB = parseInt(b.substring(1).split('__')[0], 10);
      return vA - vB;
    });

  console.log(`2. Found ${files.length} migration files. Executing in order...`);

  for (const file of files) {
    const filePath = path.join(migrationDir, file);
    const sql = fs.readFileSync(filePath, 'utf8').trim();
    if (!sql) continue;
    try {
      await conn.query(sql);
      console.log(`  ✓ ${file} passed.`);
    } catch (err) {
      console.error(`  ❌ ERROR in ${file}:`, err.message);
      conn.end();
      process.exit(1);
    }
  }

  const [tables] = await conn.execute("SHOW TABLES;");
  console.log(`\n🎉 ALL MIGRATIONS PASSED SUCCESSFULLY! Total tables created: ${tables.length}`);
  conn.end();
}

testAllMigrations();
