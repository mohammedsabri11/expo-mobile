require('dotenv').config();
const { sequelize } = require('../config/database');
const { seed } = require('./seed');

async function resetAndSeed() {
  try {
    console.log('🔄 Resetting database...\n');

    // Connect to database
    await sequelize.authenticate();
    console.log('✅ Database connected\n');

    // Drop all tables and recreate
    console.log('🗑️ Dropping all tables...');
    await sequelize.sync({ force: true });
    console.log('✅ Tables recreated\n');

    // Run seeder
    await seed();
  } catch (error) {
    console.error('❌ Reset failed:', error);
    process.exit(1);
  }
}

resetAndSeed();
