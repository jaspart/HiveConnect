# Use the official Node.js image.
FROM node:20-slim

# Create and change to the app directory.
WORKDIR /usr/src/app

# Copy application dependency manifests to the container image.
COPY package*.json ./

# Install dependencies.
RUN npm install

# Copy local code to the container image.
COPY . .

# Generate Prisma client
RUN npx prisma generate

# Build the app
RUN npm run build

# Service must listen to $PORT environment variable.
# Reference: https://cloud.google.com/run/docs/reference/container-contract#port
ENV PORT 8080

# Run the web service on container startup.
CMD [ "npm", "start" ]
