const app = require('./app');
const config = require('./config');
const { connectDB } = require('./config/database');

// Import models to set up associations
require('./models');

const startServer = async () => {
  try {
    // Connect to database
    await connectDB();

    // Start server
    app.listen(config.port, () => {
      console.log(`
╔═══════════════════════════════════════════════╗
║           Maham Exhibition API                ║
╠═══════════════════════════════════════════════╣
║  Environment: ${config.nodeEnv.padEnd(30)}║
║  Port: ${config.port.toString().padEnd(37)}║
║  API URL: http://localhost:${config.port}/api/v1       ║
╚═══════════════════════════════════════════════╝
      `);
    });
  } catch (error) {
    console.error('Failed to start server:', error);
    process.exit(1);
  }
};

// Handle unhandled promise rejections
process.on('unhandledRejection', (err) => {
  console.error('Unhandled Rejection:', err);
  process.exit(1);
});

// Handle uncaught exceptions
process.on('uncaughtException', (err) => {
  console.error('Uncaught Exception:', err);
  process.exit(1);
});

// Graceful shutdown
process.on('SIGTERM', () => {
  console.log('SIGTERM received. Shutting down gracefully...');
  process.exit(0);
});

startServer();
