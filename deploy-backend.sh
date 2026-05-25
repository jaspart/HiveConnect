#!/bin/bash

# Configuration
PROJECT_ID="your-project-id"
REGION="us-central1"
REPO_NAME="backend-images"

# 1. Build the Docker image
echo "Building backend image..."
cd backend
docker build -t ${REGION}-docker.pkg.dev/${PROJECT_ID}/${REPO_NAME}/backend:latest .

# 2. Push to Artifact Registry
echo "Pushing image to Artifact Registry..."
# Ensure you have run 'gcloud auth configure-docker ${REGION}-docker.pkg.dev'
docker push ${REGION}-docker.pkg.dev/${PROJECT_ID}/${REPO_NAME}/backend:latest

# 3. Update Cloud Run (if already created by Terraform)
echo "Updating Cloud Run service..."
gcloud run deploy hiveconnect-backend \
  --image ${REGION}-docker.pkg.dev/${PROJECT_ID}/${REPO_NAME}/backend:latest \
  --region ${REGION} \
  --project ${PROJECT_ID}
