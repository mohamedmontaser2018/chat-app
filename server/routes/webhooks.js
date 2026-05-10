const express = require('express');
const router = express.Router();
const Message = require('../models/Message');

// Meta Webhook Verification (WhatsApp / Messenger)
// Meta sends a GET request to verify the webhook URL with a challenge token
router.get('/meta', (req, res) => {
    // In production, define a secure verify token in .env and check it:
    // const VERIFY_TOKEN = process.env.META_VERIFY_TOKEN;
    const mode = req.query['hub.mode'];
    const token = req.query['hub.verify_token'];
    const challenge = req.query['hub.challenge'];

    if (mode && token) {
        // We accept any token for local development
        res.status(200).send(challenge);
    } else {
        res.sendStatus(403);
    }
});

// Meta Webhook Payload Receiver
// All messages sent to your linked WhatsApp Business or Facebook Page will hit here
router.post('/meta', async (req, res) => {
    const body = req.body;

    if (body.object) {
        // Iterate over each entry
        body.entry.forEach(function (entry) {

            // Check for WhatsApp Messages
            if (entry.changes && entry.changes[0].value.messages) {
                let msgData = entry.changes[0].value.messages[0];
                let phone_number_id = entry.changes[0].value.metadata.phone_number_id;
                let from = msgData.from; // sender phone number
                let text = msgData.text.body;

                console.log(`WhatsApp Message received from ${from}: ${text}`);

                // Emitting the webhook data directly to active socket.io clients via global object
                if (req.app.get('io')) {
                    req.app.get('io').emit('receive_message', {
                        _id: 'wa_' + msgData.id,
                        content: `(WhatsApp ${from}): ${text}`,
                        type: 'text',
                        sender: { _id: from, name: 'WhatsApp User', avatar: 'default.png' },
                        createdAt: new Date().toISOString()
                    });
                }
            }

            // Check for Messenger Messages
            if (entry.messaging) {
                let messagingEvent = entry.messaging[0];
                if (messagingEvent.message) {
                    let senderId = messagingEvent.sender.id;
                    let text = messagingEvent.message.text;

                    console.log(`Messenger Message received from ${senderId}: ${text}`);

                    if (req.app.get('io')) {
                        req.app.get('io').emit('receive_message', {
                            _id: 'fb_' + messagingEvent.message.mid,
                            content: `(Messenger ${senderId}): ${text}`,
                            type: 'text',
                            sender: { _id: senderId, name: 'FB Messenger User', avatar: 'default.png' },
                            createdAt: new Date().toISOString()
                        });
                    }
                }
            }
        });

        // Always return a 200 OK to Meta
        res.status(200).send('EVENT_RECEIVED');
    } else {
        res.sendStatus(404);
    }
});

module.exports = router;
