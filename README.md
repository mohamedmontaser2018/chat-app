# ChatDash – Real-time Chat & Commerce App (Flutter + Node.js)

A full-stack messaging platform: a **Flutter** mobile client talking to a **Node.js / Express** API with **Socket.IO** real-time events, **MongoDB** persistence and **Firebase Cloud Messaging** push notifications. It also includes a small in-chat product catalogue with carts and orders, plus a web admin dashboard.

![Flutter](https://img.shields.io/badge/Flutter-02569B?logo=flutter&logoColor=white) ![Node.js](https://img.shields.io/badge/Node.js-339933?logo=nodedotjs&logoColor=white) ![Express](https://img.shields.io/badge/Express-000000?logo=express) ![Socket.IO](https://img.shields.io/badge/Socket.IO-010101?logo=socketdotio) ![MongoDB](https://img.shields.io/badge/MongoDB-47A248?logo=mongodb&logoColor=white) ![Firebase](https://img.shields.io/badge/Firebase-FFCA28?logo=firebase&logoColor=black) ![Docker](https://img.shields.io/badge/Docker-2496ED?logo=docker&logoColor=white)

## Features
- JWT authentication (register / login), profile and settings with light/dark theme
- One-to-one conversations and group **rooms** with live delivery over Socket.IO
- Image upload (Multer) and shareable links
- Push notifications via Firebase Cloud Messaging + local notifications
- Product catalogue, cart and orders inside the app
- Web admin dashboard (`server/public/dashboard`) protected by an admin middleware

## Architecture
```
flutter_chat/            Flutter client (Provider state management, Dio, socket_io_client)
  lib/providers          auth, chat and theme state
  lib/services           REST (api_service) and real-time (socket_service) layers
  lib/screens            auth, home tabs (conversations, rooms, contacts, products), chat, profile, settings
server/                  Node.js API
  routes/                auth, users, conversations, messages, rooms, products, carts, orders, upload, webhooks
  models/                Mongoose schemas
  socket/                Socket.IO event handlers
  middleware/            JWT auth and admin guard
docker-compose.yml       API + MongoDB
```

## Run locally
```bash
# backend (Docker)
docker compose up --build          # API on http://localhost:5000, MongoDB on 27017

# mobile app
cd flutter_chat
flutter pub get
flutter run
```
Push notifications are optional: place a Firebase service-account file at `server/config/firebase-adminsdk.json` (not committed) and add your own Firebase config to the Flutter app.
