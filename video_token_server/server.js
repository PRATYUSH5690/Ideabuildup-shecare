const express = require('express');
const cors = require('cors');
const { RtcTokenBuilder, RtcRole } = require('agora-token');
require('dotenv').config();

const app = express();
const PORT = process.env.PORT || 3000;

// Middleware
app.use(cors());
app.use(express.json());

// Environment variables validation
const AGORA_APP_ID = process.env.AGORA_APP_ID;
const AGORA_APP_CERT = process.env.AGORA_APP_CERT;
const OPTIONAL_ADMIN_API_KEY = process.env.OPTIONAL_ADMIN_API_KEY;

if (!AGORA_APP_ID || !AGORA_APP_CERT) {
  console.error('ERROR: Missing required environment variables AGORA_APP_ID or AGORA_APP_CERT');
  process.exit(1);
}

// Optional API key authentication middleware
const authenticateApiKey = (req, res, next) => {
  if (!OPTIONAL_ADMIN_API_KEY) {
    // If no API key is configured, skip authentication
    return next();
  }
  
  const apiKey = req.headers['x-api-key'];
  if (!apiKey || apiKey !== OPTIONAL_ADMIN_API_KEY) {
    return res.status(401).json({ error: 'Unauthorized: Invalid or missing API key' });
  }
  
  next();
};

// Health check endpoint
app.get('/health', (req, res) => {
  res.json({ status: 'ok', timestamp: new Date().toISOString() });
});

// Root endpoint
app.get('/', (req, res) => {
  res.json({
    service: 'SheCare Agora Token Server',
    status: 'running',
    endpoints: {
      health: '/health',
      token: '/token (POST)'
    }
  });
});

// Token generation endpoint
app.post('/token', authenticateApiKey, (req, res) => {
  try {
    const { channel, uid } = req.body;
    
    // Validate required fields
    if (!channel || typeof channel !== 'string' || channel.trim() === '') {
      return res.status(400).json({ error: 'Invalid or missing channel name' });
    }
    
    // Use provided uid or default to 0 (which means Agora will auto-assign)
    const userId = uid !== undefined ? parseInt(uid, 10) : 0;
    
    if (isNaN(userId) || userId < 0) {
      return res.status(400).json({ error: 'Invalid uid: must be a non-negative integer' });
    }
    
    // Token expiration time: 24 hours from now
    const expirationTimeInSeconds = 3600 * 24;
    const currentTimestamp = Math.floor(Date.now() / 1000);
    const privilegeExpiredTs = currentTimestamp + expirationTimeInSeconds;
    
    // Generate RTC token
    const token = RtcTokenBuilder.buildTokenWithUid(
      AGORA_APP_ID,
      AGORA_APP_CERT,
      channel,
      userId,
      RtcRole.PUBLISHER, // Allow both publishing and subscribing
      privilegeExpiredTs
    );
    
    res.json({
      token,
      appId: AGORA_APP_ID,
      channel,
      uid: userId,
      expiresAt: new Date(privilegeExpiredTs * 1000).toISOString()
    });
  } catch (error) {
    console.error('Error generating token:', error);
    res.status(500).json({ error: 'Internal server error generating token' });
  }
});

// Start server
app.listen(PORT, () => {
  console.log(`Agora Token Server running on port ${PORT}`);
  console.log(`API Key authentication: ${OPTIONAL_ADMIN_API_KEY ? 'ENABLED' : 'DISABLED'}`);
});
