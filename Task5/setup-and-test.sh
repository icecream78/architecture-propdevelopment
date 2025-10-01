#!/bin/bash

echo "=== Testing Network Policies in propdevelopment namespace ==="

# Очищаем все
echo "1. Cleaning up..."
kubectl delete namespace propdevelopment --ignore-not-found=true
kubectl delete networkpolicies -n propdevelopment --all
sleep 5

# Создаем namespace
echo "2. Creating namespace..."
kubectl apply -f namespace.yaml
sleep 2

# Развертываем сервисы
echo "3. Deploying services..."
kubectl apply -f all-services.yaml

# Ждем готовности подов
echo "4. Waiting for pods to be ready..."
for i in {1..30}; do
    READY_COUNT=$(kubectl get pods -n propdevelopment -o jsonpath='{.items[*].status.conditions[?(@.type=="Ready")].status}' | tr ' ' '\n' | grep -c "True" || true)
    if [ "$READY_COUNT" -eq 4 ]; then
        echo "✅ All pods are ready!"
        break
    fi
    echo "Waiting for pods... ($i/30)"
    sleep 5
done

# Применяем NetworkPolicy
echo "5. Applying network policies..."
kubectl apply -f network-policies.yaml
sleep 10  # Даем время политикам примениться

# Получаем имена подов
echo "6. Getting pod names..."
FRONTEND_POD=$(kubectl get pods -n propdevelopment -l role=front-end -o jsonpath='{.items[0].metadata.name}')
BACKEND_POD=$(kubectl get pods -n propdevelopment -l role=back-end-api -o jsonpath='{.items[0].metadata.name}')
ADMIN_FRONTEND_POD=$(kubectl get pods -n propdevelopment -l role=admin-front-end -o jsonpath='{.items[0].metadata.name}')
ADMIN_BACKEND_POD=$(kubectl get pods -n propdevelopment -l role=admin-back-end-api -o jsonpath='{.items[0].metadata.name}')

echo ""
echo "Pods:"
echo "- Frontend: $FRONTEND_POD"
echo "- Backend: $BACKEND_POD"
echo "- Admin Frontend: $ADMIN_FRONTEND_POD"
echo "- Admin Backend: $ADMIN_BACKEND_POD"
echo ""

# Проверяем NetworkPolicy
echo "7. Current NetworkPolicies:"
kubectl get networkpolicies -n propdevelopment

echo ""
echo "=== Testing Connections ==="

test_connection() {
    local source_pod=$1
    local target_service=$2
    local description=$3
    local expected=$4

    echo -n "$description: "

    result=$(kubectl exec $source_pod -n propdevelopment -- curl -s -o /dev/null -w "%{http_code}" --connect-timeout 3 http://$target_service:80 2>/dev/null || echo "000")

    if [ "$result" = "200" ]; then
        if [ "$expected" = "ALLOW" ]; then
            echo "✅ ALLOWED (expected)"
        else
            echo "❌ ALLOWED (should be BLOCKED)"
        fi
    else
        if [ "$expected" = "BLOCK" ]; then
            echo "✅ BLOCKED (expected)"
        else
            echo "❌ BLOCKED (should be ALLOWED)"
        fi
    fi
}

echo ""
echo "--- EXPECTED TO BE ALLOWED ---"
test_connection "$FRONTEND_POD" "back-end-api-app" "front-end -> back-end-api" "ALLOW"
test_connection "$BACKEND_POD" "front-end-app" "back-end-api -> front-end" "ALLOW"
test_connection "$ADMIN_FRONTEND_POD" "admin-back-end-api-app" "admin-front-end -> admin-back-end-api" "ALLOW"

echo ""
echo "--- EXPECTED TO BE BLOCKED ---"
test_connection "$FRONTEND_POD" "admin-back-end-api-app" "front-end -> admin-back-end-api" "BLOCK"
test_connection "$BACKEND_POD" "admin-back-end-api-app" "back-end-api -> admin-back-end-api" "BLOCK"
test_connection "$FRONTEND_POD" "admin-front-end-app" "front-end -> admin-front-end" "BLOCK"
test_connection "$ADMIN_FRONTEND_POD" "back-end-api-app" "admin-front-end -> back-end-api" "BLOCK"

echo ""
echo "=== Final Status ==="
kubectl get all -n propdevelopment

echo ""
echo "=== Test Complete ==="