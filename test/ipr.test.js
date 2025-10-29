const { expect } = require("chai");
const { ethers } = require("hardhat");

describe("IPRRegistry", function () {
  let ipr, owner, addr1, addr2;
  beforeEach(async () => {
    [owner, addr1, addr2] = await ethers.getSigners();
    const IPR = await ethers.getContractFactory("IPRRegistry");
    ipr = await IPR.deploy();
    await ipr.deployed();
  });

  it("registers IPR and returns id", async () => {
    const ipfsHash = "QmFakeHash";
    const metadataHash = ethers.utils.keccak256(ethers.utils.toUtf8Bytes(ipfsHash + "meta"));
    const tx = await ipr.connect(addr1).registerIPR("MyArt", "desc", ipfsHash, metadataHash);
    const receipt = await tx.wait();
    const filter = ipr.filters.IPRRegistered();
    const events = await ipr.queryFilter(filter);
    expect(events.length).to.equal(1);
    const id = events[0].args[0].toNumber();
    const info = await ipr.getIPR(id);
    expect(info[1]).to.equal("MyArt");
    expect(info[5]).to.equal(addr1.address);
  });

  it("licenses can be created and accepted", async () => {
    const ipfsHash = "QmFake";
    const metadataHash = ethers.utils.keccak256(ethers.utils.toUtf8Bytes(ipfsHash + "m"));
    const tx = await ipr.connect(addr1).registerIPR("T", "D", ipfsHash, metadataHash);
    const events = await ipr.queryFilter(ipr.filters.IPRRegistered());
    const id = events[0].args[0].toNumber();

    await ipr.connect(addr1).createLicense(id, addr2.address, "terms", ethers.utils.parseEther("0.01"), 0);
    const licenseEvents = await ipr.queryFilter(ipr.filters.LicenseCreated());
    expect(licenseEvents.length).to.equal(1);
    const licenseId = licenseEvents[0].args[1].toNumber();

    await ipr.connect(addr2).acceptLicense(licenseId, { value: ethers.utils.parseEther("0.01") });
    const accepted = await ipr.queryFilter(ipr.filters.LicenseAccepted());
    expect(accepted.length).to.equal(1);
  });
});
