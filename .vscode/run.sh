#!/bin/bash

# -------------------------
# 1. Start Hardhat node
# -------------------------
echo "Starting Hardhat node..."
gnome-terminal -- bash -c "npx hardhat node"

sleep 5 # wait for node to start

# -------------------------
# 2. Deploy contract
# -------------------------
echo "Deploying IPRRegistry contract..."
DEPLOY_OUTPUT=$(npx hardhat run scripts/deploy.js --network localhost)
echo "$DEPLOY_OUTPUT"

# Extract contract address from deploy output
CONTRACT_ADDRESS=$(echo "$DEPLOY_OUTPUT" | grep -o '0x[0-9a-fA-F]\{40\}')
echo "Deployed contract address: $CONTRACT_ADDRESS"

# -------------------------
# 3. Update backend with deployed address
# -------------------------
echo "Updating backend contract address..."
BACKEND_FILE="./backend/index.js"
sed -i "s/REPLACE_WITH_DEPLOYED_ADDRESS/$CONTRACT_ADDRESS/" $BACKEND_FILE

# -------------------------
# 4. Start backend
# -------------------------
echo "Starting backend server..."
cd backend
gnome-terminal -- bash -c "node index.js"
cd ..

# -------------------------
# 5. Start frontend
# -------------------------
echo "Starting frontend..."
cd frontend
gnome-terminal -- bash -c "npm start"
cd ..

echo "All services started!"
