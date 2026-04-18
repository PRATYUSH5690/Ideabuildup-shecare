const express = require('express');
const cors = require('cors');
const { RtcTokenBuilder, RtcRole } = require('agora-token');
require('dotenv').config();

const app = express();
const PORT = process.env.PORT || 3000;

// Middleware
app.use(cors());
app.use(express.json());

// Environment variables
const AGORA_APP_ID = process.env.AGORA_APP_ID;
const AGORA_APP_CERT = process.env.AGORA_APP_CERT;
const OPTIONAL_ADMIN_API_KEY = process.env.OPTIONAL_ADMIN_API_KEY;

const HAS_AGORA_CONFIG = Boolean(AGORA_APP_ID && AGORA_APP_CERT);

if (!HAS_AGORA_CONFIG) {
  console.warn(
    'WARNING: Missing AGORA_APP_ID/AGORA_APP_CERT. /token endpoint will be unavailable until configured.'
  );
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
      token: '/token (POST)',
      profileValidate: '/api/profile/validate (POST)'
    }
  });
});

// ------------------------------------------------------------
// PROFILE VALIDATION
// ------------------------------------------------------------

const NAME_ALLOWED = /^[a-zA-Z][a-zA-Z\s\-']*$/;
const EMAIL_REGEX = /^[^@\s]+@[^@\s]+\.[^@\s]+$/;

function calculateAgeYears(dob, now) {
  let age = now.getFullYear() - dob.getFullYear();
  const m = now.getMonth() - dob.getMonth();
  if (m < 0 || (m === 0 && now.getDate() < dob.getDate())) {
    age--;
  }
  return age;
}

function validateUserProfilePayload(payload) {
  const errors = {};

  const displayNameRaw = payload?.displayName;
  const emailRaw = payload?.email;
  const dateOfBirthRaw = payload?.dateOfBirth;

  const displayName = typeof displayNameRaw === 'string' ? displayNameRaw.trim() : '';
  const email = typeof emailRaw === 'string' ? emailRaw.trim() : '';

  // Name (required)
  if (!displayName) {
    errors.displayName = 'Please enter your name';
  } else if (displayName.length < 2) {
    errors.displayName = 'Name is too short';
  } else if (displayName.length > 50) {
    errors.displayName = 'Name is too long';
  } else if (!NAME_ALLOWED.test(displayName)) {
    errors.displayName = 'Name contains invalid characters';
  }

  // Email (optional)
  if (email) {
    if (!EMAIL_REGEX.test(email)) {
      errors.email = 'Please enter a valid email';
    }
  }

  // DOB (required, min age)
  let dob = null;
  if (!dateOfBirthRaw) {
    errors.dateOfBirth = 'Please select your date of birth';
  } else if (typeof dateOfBirthRaw !== 'string') {
    errors.dateOfBirth = 'Please select your date of birth';
  } else {
    const parsed = new Date(dateOfBirthRaw);
    if (Number.isNaN(parsed.getTime())) {
      errors.dateOfBirth = 'Please select your date of birth';
    } else {
      dob = parsed;

      const now = new Date();
      const today = new Date(now.getFullYear(), now.getMonth(), now.getDate());
      const dobDay = new Date(dob.getFullYear(), dob.getMonth(), dob.getDate());
      if (dobDay > today) {
        errors.dateOfBirth = "Date of birth can't be in the future";
      } else {
        const age = calculateAgeYears(dobDay, today);
        if (age < 13) {
          errors.dateOfBirth = 'SheCare is designed for users aged 13+';
        }
      }
    }
  }

  const isValid = Object.keys(errors).length === 0;
  const normalized = isValid
    ? {
        displayName,
        email: email || null,
        dateOfBirth: new Date(dob.getFullYear(), dob.getMonth(), dob.getDate()).toISOString()
      }
    : null;

  return { isValid, errors, normalized };
}

// Validate profile payload
app.post('/api/profile/validate', authenticateApiKey, (req, res) => {
  const result = validateUserProfilePayload(req.body);
  if (!result.isValid) {
    return res.status(400).json({
      isValid: false,
      errors: result.errors
    });
  }

  return res.json({
    isValid: true,
    normalized: result.normalized
  });
});

// Token generation endpoint
app.post('/token', authenticateApiKey, (req, res) => {
  try {
    if (!HAS_AGORA_CONFIG) {
      return res.status(500).json({
        error:
          'Token generation is not configured. Set AGORA_APP_ID and AGORA_APP_CERT in your environment.'
      });
    }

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
