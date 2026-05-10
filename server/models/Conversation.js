const mongoose = require('mongoose');

const conversationSchema = new mongoose.Schema({
    participants: [{
        type: mongoose.Schema.Types.ObjectId,
        ref: 'User',
    }],
    lastMessage: {
        type: mongoose.Schema.Types.ObjectId,
        ref: 'Message',
        default: null,
    },
}, { timestamps: true });

// Ensure participants combination is unique (not directly supported by simple unique index for array contents without custom validation or specific queries, but we handle it in controller)

module.exports = mongoose.model('Conversation', conversationSchema);
