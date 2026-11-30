#!/bin/bash
set -e

echo "== Checking tools =="
command -v minikube >/dev/null || { echo "minikube not installed"; exit 1; }
command -v kubectl  >/dev/null || { echo "kubectl not installed"; exit 1; }

echo "== Starting Minikube =="
if minikube status | grep -q "host: Running"; then
  echo "Minikube already running"
else
  minikube start --driver=docker --memory=4096 --cpus=2
fi

echo "== Building the webapp image inside Minikube =="
chmod +x mvnw
./mvnw clean package -DskipTests
eval $(minikube docker-env)
docker build -t springhello:1.0 .

echo "== Applying Kubernetes files =="
kubectl apply -f k8s/mysql-configmap.yaml
kubectl apply -f k8s/pv.yaml
kubectl apply -f k8s/pvc.yaml
kubectl apply -f k8s/mysql-deployment.yaml
kubectl apply -f k8s/nexus-deployment.yaml
kubectl apply -f k8s/jenkins-deployment.yaml
kubectl apply -f k8s/service.yaml
kubectl apply -f k8s/webapp-deployment.yaml

echo "== Waiting for MySQL =="
kubectl rollout status deployment/mysql --timeout=180s

echo "== Status check =="
kubectl get configmaps
kubectl get pv,pvc
kubectl get deployments
kubectl get services
kubectl get pods

echo "== URLs =="
minikube service jenkins-service --url
minikube service nexus-service --url
minikube service webapp-service --url
