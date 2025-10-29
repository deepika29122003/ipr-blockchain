// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

/// @title IPR Registry - register, verify, license digital works
contract IPRRegistry {
    uint256 private nextId = 1;
    address public admin;

    constructor() {
        admin = msg.sender;
    }

    struct License {
        uint256 licenseId;
        address licensee;
        string terms; // small text or IPFS link to terms
        uint256 fee; // in wei
        uint256 expiry; // unix timestamp
        bool active;
    }

    struct IPR {
        uint256 id;
        string title;
        string description;
        string ipfsHash;      // file content or archive placed in IPFS
        bytes32 metadataHash; // keccak256(ipfsHash + metadata)
        address owner;
        uint256 timestamp;
        uint256[] licenseIds;
        bool exists;
    }

    mapping(uint256 => IPR) private iprs;
    mapping(uint256 => License) private licenses;
    mapping(uint256 => uint256) public licenseToIPR; // mapping to avoid linear search
    uint256 private nextLicenseId = 1;

    // Events
    event IPRRegistered(uint256 indexed id, address indexed owner, string ipfsHash, bytes32 metadataHash);
    event OwnershipTransferred(uint256 indexed id, address indexed oldOwner, address indexed newOwner);
    event LicenseCreated(uint256 indexed iprId, uint256 indexed licenseId, address indexed licensee);
    event LicenseAccepted(uint256 indexed licenseId, address indexed licensee);
    event LicenseRevoked(uint256 indexed licenseId);

    // Register a new IPR
    function registerIPR(
        string memory title,
        string memory description,
        string memory ipfsHash,
        bytes32 metadataHash
    ) public returns (uint256) {
        uint256 id = nextId++;
        IPR storage item = iprs[id];
        item.id = id;
        item.title = title;
        item.description = description;
        item.ipfsHash = ipfsHash;
        item.metadataHash = metadataHash;
        item.owner = msg.sender;
        item.timestamp = block.timestamp;
        item.exists = true;

        emit IPRRegistered(id, msg.sender, ipfsHash, metadataHash);
        return id;
    }

    // Retrieve IPR basic info
    function getIPR(uint256 id) public view returns (
        uint256, string memory, string memory, string memory, bytes32, address, uint256, uint256[] memory
    ) {
        require(iprs[id].exists, "IPR not found");
        IPR storage item = iprs[id];
        return (item.id, item.title, item.description, item.ipfsHash, item.metadataHash, item.owner, item.timestamp, item.licenseIds);
    }

    // Transfer ownership
    function transferOwnership(uint256 id, address newOwner) public {
        require(iprs[id].exists, "IPR not found");
        require(msg.sender == iprs[id].owner, "only owner can transfer");
        address old = iprs[id].owner;
        iprs[id].owner = newOwner;
        emit OwnershipTransferred(id, old, newOwner);
    }

    // Create a license (creator creates license offer)
    function createLicense(uint256 iprId, address licensee, string memory terms, uint256 fee, uint256 expiry) public returns (uint256) {
        require(iprs[iprId].exists, "IPR not found");
        require(msg.sender == iprs[iprId].owner, "only owner can create license");
        uint256 lid = nextLicenseId++;
        License storage lic = licenses[lid];
        lic.licenseId = lid;
        lic.licensee = licensee;
        lic.terms = terms;
        lic.fee = fee;
        lic.expiry = expiry;
        lic.active = true;
        iprs[iprId].licenseIds.push(lid);
        licenseToIPR[lid] = iprId;

        emit LicenseCreated(iprId, lid, licensee);
        return lid;
    }

    // Licensee accepts license and pays fee
    function acceptLicense(uint256 licenseId) public payable {
        License storage lic = licenses[licenseId];
        require(lic.active, "license not active");
        require(msg.sender == lic.licensee, "only designated licensee can accept");
        require(msg.value >= lic.fee, "insufficient payment");

        uint256 iprIdFound = licenseToIPR[licenseId];
        require(iprIdFound != 0, "associated IPR not found");

        address owner = iprs[iprIdFound].owner;
        payable(owner).transfer(msg.value);

        emit LicenseAccepted(licenseId, msg.sender);
    }

    // Revoke a license (owner)
    function revokeLicense(uint256 licenseId) public {
        uint256 iprIdFound = licenseToIPR[licenseId];
        require(iprIdFound != 0, "associated IPR not found");
        require(msg.sender == iprs[iprIdFound].owner, "only owner can revoke");
        licenses[licenseId].active = false;
        emit LicenseRevoked(licenseId);
    }

    // Admin helper to fetch license
    function getLicense(uint256 licenseId) public view returns (uint256, address, string memory, uint256, uint256, bool) {
        License storage lic = licenses[licenseId];
        return (lic.licenseId, lic.licensee, lic.terms, lic.fee, lic.expiry, lic.active);
    }
}
