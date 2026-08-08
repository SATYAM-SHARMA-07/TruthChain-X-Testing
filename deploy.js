const hre = require("hardhat");
async function main() {
    console.log("Deploying TruthChain Contract...\n");
    const TruthChain = await hre.ethers.getContractFactory("TruthChain");
    const truthChain = await TruthChain.deploy();
    await truthChain.waitForDeployment();
    const address = await truthChain.getAddress();
    console.log("---------------------------------------");
    console.log("TruthChain Successfully Deployed");
    console.log("---------------------------------------");
    console.log("Contract Address :", address);
    console.log("---------------------------------------");
}
main().catch((error) => {
    console.error(error);
    process.exitCode = 1;
});