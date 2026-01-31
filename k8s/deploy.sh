# Apply all resources in order

# 1. PostgreSQL ConfigMap (init data)
kubectl apply -f postgres-configmap.yaml

# 2. PostgreSQL (Database)
kubectl apply -f postgres-deployment.yaml

# Wait for postgres to be ready
echo "Waiting for PostgreSQL to be ready..."
kubectl wait --for=condition=ready pod -l app=postgres --timeout=120s

# 3. Backend (API Server)
kubectl apply -f backend-deployment.yaml

# Wait for backend to be ready
echo "Waiting for Backend to be ready..."
kubectl wait --for=condition=ready pod -l app=backend --timeout=120s

# 4. Frontend (Web UI)
kubectl apply -f frontend-deployment.yaml

# Wait for frontend to be ready
echo "Waiting for Frontend to be ready..."
kubectl wait --for=condition=ready pod -l app=frontend --timeout=120s

# Show all resources
echo ""
echo "=== All Resources ==="
kubectl get all

# Get the application URL
echo ""
echo "=== Application URL ==="
minikube service frontend --url
