#!/bin/bash
set -e

echo " Starting Blue/Green Deployment Verification..."
echo "---------------------------------------------"

# Colors for readability
GREEN="\033[0;32m"
RED="\033[0;31m"
NC="\033[0m"

# Wait for Nginx and apps to start
echo " Waiting for services to be ready..."
sleep 10

echo " Checking baseline response (Blue should be active)..."
BASELINE=$(curl -s -i http://localhost:8080/version)
echo "$BASELINE" | grep "200 OK" >/dev/null || { echo -e "${RED} App did not return 200 baseline${NC}"; exit 1; }

BLUE_POOL=$(echo "$BASELINE" | grep "X-App-Pool" | awk '{print $2}' | tr -d '\r')
BLUE_RELEASE=$(echo "$BASELINE" | grep "X-Release-Id" | awk '{print $2}' | tr -d '\r')

if [ "$BLUE_POOL" != "blue" ]; then
  echo -e "${RED} Expected Blue pool active, got $BLUE_POOL${NC}"
  exit 1
fi

echo -e "${GREEN} Blue is active. Release: $BLUE_RELEASE${NC}"
echo "---------------------------------------------"

# Trigger chaos in Blue
echo " Triggering chaos on Blue..."
curl -s -X POST http://localhost:8081/chaos/start?mode=error >/dev/null || true
sleep 5

echo " Checking if failover to Green occurred..."
RESPONSE=$(curl -s -i http://localhost:8080/version)
echo "$RESPONSE" | grep "200 OK" >/dev/null || { echo -e "${RED} App failed after chaos${NC}"; exit 1; }

GREEN_POOL=$(echo "$RESPONSE" | grep "X-App-Pool" | awk '{print $2}' | tr -d '\r')
GREEN_RELEASE=$(echo "$RESPONSE" | grep "X-Release-Id" | awk '{print $2}' | tr -d '\r')

if [ "$GREEN_POOL" != "green" ]; then
  echo -e "${RED} Expected failover to Green, got $GREEN_POOL${NC}"
  exit 1
fi

echo -e "${GREEN} Failover successful! Now serving from Green ($GREEN_RELEASE).${NC}"
echo "---------------------------------------------"

# Verify stability (no non-200 responses)
echo " Running stability test (10 requests)..."
for i in {1..10}; do
  CODE=$(curl -s -o /dev/null -w "%{http_code}" http://localhost:8080/version)
  if [ "$CODE" != "200" ]; then
    echo -e "${RED} Request #$i failed (HTTP $CODE)${NC}"
    exit 1
  fi
  sleep 1
done

echo -e "${GREEN} All 10 requests successful after failover.${NC}"

# Stop chaos
curl -s -X POST http://localhost:8081/chaos/stop >/dev/null || true

echo " Verification complete. Blue/Green failover works correctly!"
