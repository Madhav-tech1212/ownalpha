const hre = require("hardhat");

async function main() {
  const [deployer] = await hre.ethers.getSigners();

  console.log("Deploying from:", deployer.address);

  const Factory = await hre.ethers.getContractFactory("MovieFactory");
  const factory = await Factory.deploy();

  await factory.waitForDeployment();

  console.log("MovieFactory deployed to:", await factory.getAddress());
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});