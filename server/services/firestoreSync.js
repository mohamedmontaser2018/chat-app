const admin = require('../config/firebase');

function isFirestoreReady() {
    return Array.isArray(admin.apps) && admin.apps.length > 0;
}

function toIso(value) {
    if (!value) return null;
    return value instanceof Date ? value.toISOString() : value;
}

function toId(value) {
    if (value === null || value === undefined) return null;
    return String(value);
}

async function safeSet(collection, docId, data) {
    if (!isFirestoreReady()) return false;
    try {
        await admin.firestore().collection(collection).doc(docId).set(data, { merge: true });
        return true;
    } catch (error) {
        console.error(`[Firestore Sync] ${collection}/${docId} sync failed:`, error.message);
        return false;
    }
}

async function syncUser(user) {
    if (!user?._id) return false;
    return safeSet('users', toId(user._id), {
        _id: toId(user._id),
        name: user.name || null,
        email: user.email || null,
        avatar: user.avatar || 'default.png',
        role: user.role || 'user',
        themePreference: user.themePreference || 'system',
        isOnline: !!user.isOnline,
        lastSeen: toIso(user.lastSeen),
        createdAt: toIso(user.createdAt),
        updatedAt: toIso(user.updatedAt),
    });
}

async function syncConversation(conversation) {
    if (!conversation?._id) return false;
    return safeSet('conversations', toId(conversation._id), {
        _id: toId(conversation._id),
        participants: Array.isArray(conversation.participants)
            ? conversation.participants.map((p) => toId(p?._id || p))
            : [],
        lastMessage: toId(conversation.lastMessage?._id || conversation.lastMessage),
        createdAt: toIso(conversation.createdAt),
        updatedAt: toIso(conversation.updatedAt),
    });
}

async function syncRoom(room) {
    if (!room?._id) return false;
    return safeSet('rooms', toId(room._id), {
        _id: toId(room._id),
        name: room.name || null,
        description: room.description || '',
        avatar: room.avatar || 'group_default.png',
        admin: toId(room.admin?._id || room.admin),
        members: Array.isArray(room.members)
            ? room.members.map((m) => toId(m?._id || m))
            : [],
        lastMessage: toId(room.lastMessage?._id || room.lastMessage),
        createdAt: toIso(room.createdAt),
        updatedAt: toIso(room.updatedAt),
    });
}

async function syncMessage(message) {
    if (!message?._id) return false;
    return safeSet('messages', toId(message._id), {
        _id: toId(message._id),
        sender: toId(message.sender?._id || message.sender),
        content: message.content || '',
        type: message.type || 'text',
        room: toId(message.room?._id || message.room),
        conversation: toId(message.conversation?._id || message.conversation),
        readBy: Array.isArray(message.readBy)
            ? message.readBy.map((entry) => ({
                user: toId(entry.user?._id || entry.user),
                readAt: toIso(entry.readAt),
            }))
            : [],
        createdAt: toIso(message.createdAt),
        updatedAt: toIso(message.updatedAt),
    });
}

async function syncProduct(product) {
    if (!product?._id) return false;
    return safeSet('products', toId(product._id), {
        _id: toId(product._id),
        name: product.name || null,
        description: product.description || '',
        image: product.image || '',
        price: Number(product.price || 0),
        currency: product.currency || 'USD',
        stock: Number(product.stock || 0),
        isActive: product.isActive !== false,
        createdBy: toId(product.createdBy?._id || product.createdBy),
        createdAt: toIso(product.createdAt),
        updatedAt: toIso(product.updatedAt),
    });
}

async function syncCart(cart) {
    if (!cart?._id) return false;
    return safeSet('carts', toId(cart._id), {
        _id: toId(cart._id),
        user: toId(cart.user?._id || cart.user),
        items: Array.isArray(cart.items)
            ? cart.items.map((item) => ({
                product: toId(item.product?._id || item.product),
                quantity: Number(item.quantity || 1),
                price: Number(item.price || 0),
            }))
            : [],
        createdAt: toIso(cart.createdAt),
        updatedAt: toIso(cart.updatedAt),
    });
}

async function syncOrder(order) {
    if (!order?._id) return false;
    return safeSet('orders', toId(order._id), {
        _id: toId(order._id),
        user: toId(order.user?._id || order.user),
        items: Array.isArray(order.items)
            ? order.items.map((item) => ({
                product: toId(item.product?._id || item.product),
                quantity: Number(item.quantity || 1),
                price: Number(item.price || 0),
            }))
            : [],
        totalAmount: Number(order.totalAmount || 0),
        currency: order.currency || 'USD',
        status: order.status || 'pending',
        shippingAddress: order.shippingAddress || '',
        paymentMethod: order.paymentMethod || 'cash',
        createdAt: toIso(order.createdAt),
        updatedAt: toIso(order.updatedAt),
    });
}

module.exports = {
    syncUser,
    syncConversation,
    syncRoom,
    syncMessage,
    syncProduct,
    syncCart,
    syncOrder,
};
