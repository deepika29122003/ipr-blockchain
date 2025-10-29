
const express = require('express');
const bodyParser = require('body-parser');
const { ethers } = require('ethers');
const contractABI = require('./IPRRegistry.json').abi; // compiled contract ABI (place ABI here after compilation)
const app = express();
app.use(bodyParser.json());

const RPC_URL = "http://127.0.0.1:8545"; // hardhat node or local ganache
const provider = new ethers.providers.JsonRpcProvider(RPC_URL);
const signer = provider.getSigner(0); // first account
const CONTRACT_ADDRESS = process.env.CONTRACT_ADDRESS || "REPLACE_WITH_DEPLOYED_ADDRESS";

const ipr = new ethers.Contract(CONTRACT_ADDRESS, contractABI, signer);

app.post('/api/register', async (req, res) => {
  try {
    const { title, description, ipfsHash } = req.body;
    const metadataHash = ethers.utils.keccak256(ethers.utils.toUtf8Bytes(ipfsHash + (req.body.metadata || "")));
    const tx = await ipr.registerIPR(title, description, ipfsHash, metadataHash);
    const receipt = await tx.wait();
    res.json({ status: 'ok', txHash: receipt.transactionHash, events: receipt.events });
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: err.message });
  }
});

app.get('/api/ipr/:id', async (req, res) => {
  try {
    const id = Number(req.params.id);
    const info = await ipr.getIPR(id);
    res.json({ ok: true, ipr: info });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

const PORT = 3001;
app.listen(PORT, () => console.log(`Backend listening on ${PORT}`));
