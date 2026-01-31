# Deploy all resources in order

# 1. PostgreSQL ConfigMap (init data)
kubectl apply -f postgres-configmap.yaml

# 2. PostgreSQL (Database)
kubectl apply -f postgres-deployment.yaml

# Wait for postgres to be ready
Write-Host "Waiting for PostgreSQL to be ready..." -ForegroundColor Yellow
kubectl wait --for=condition=ready pod -l app=postgres --timeout=120s

# 3. Backend (API Server)
kubectl apply -f backend-deployment.yaml

# Wait for backend to be ready
Write-Host "Waiting for Backend to be ready..." -ForegroundColor Yellow
kubectl wait --for=condition=ready pod -l app=backend --timeout=120s

# 4. Frontend (Web UI)
kubectl apply -f frontend-deployment.yaml

# Wait for frontend to be ready
Write-Host "Waiting for Frontend to be ready..." -ForegroundColor Yellow
kubectl wait --for=condition=ready pod -l app=frontend --timeout=120s

# Show all resources
Write-Host ""
Write-Host "=== All Resources ===" -ForegroundColor Green
kubectl get all

# Get the application URL
Write-Host ""
Write-Host "=== Application URL ===" -ForegroundColor Green
minikube service frontend --url
