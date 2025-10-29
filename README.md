# IPR Management using Blockchain

## Overview
Prototype to register and manage intellectual property rights (IPR) using Solidity smart contracts, IPFS for storage, Node.js backend, and React frontend.

## Repo structure
- contracts/: Solidity smart contracts
- scripts/: deployment scripts
- test/: hardhat tests
- backend/: minimal Node/Express backend
- frontend/: minimal React frontend

## Quick start
1. Install dependencies:
   npm install
2. Run tests:
   npx hardhat test
3. Deploy to hardhat:
   npx hardhat run scripts/deploy.js --network hardhat
4. Start backend (set CONTRACT_ADDRESS env var if deployed to node):
   cd backend
   npm install
   node index.js
5. Start frontend:
   cd frontend
   npm install
   npm start

## Notes
- Update backend/IPRRegistry.json with compiled ABI after running hardhat compile.
- Replace placeholder IPFS upload code in frontend with real IPFS integration (Infura/Pinata).
- Improve licenseToIPR and security patterns before production.
