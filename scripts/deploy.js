async function main() {
  const IPR = await ethers.getContractFactory("IPRRegistry");
  const ipr = await IPR.deploy();
  await ipr.deployed();
  console.log("IPRRegistry deployed to:", ipr.address);
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
