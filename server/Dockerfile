FROM node:18-alpine

# Set working directory
WORKDIR /app

# Copy package.json and package-lock.json first to leverage Docker cache
COPY package*.json ./

# Install dependencies based on production if desired (npm ci --only=production)
RUN npm install

# Copy all source files
COPY . .

# Expose port (must match your app's port)
EXPOSE 5000

# Start server
CMD ["node", "server.js"]
