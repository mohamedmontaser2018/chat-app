const admin = require('firebase-admin');

// Ensure graceful degrading if no service account key is present
try {
    const serviceAccount = require('./firebase-adminsdk.json');
    admin.initializeApp({ credential: admin.credential.cert(serviceAccount) });
    console.log('Firebase Admin initialized with real credentials');
} catch (error) {
    console.error('Firebase Admin initialization error', error.message);
}

module.exports = admin;
