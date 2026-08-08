const hre = require("hardhat");

async function main() {

    const CONTRACT_ADDRESS = "0x5FbDB2315678afecb367f032d93F642f64180aa3";

    const [owner, publisher, factChecker, expert] = await hre.ethers.getSigners();

    const truthChain = await hre.ethers.getContractAt(
        "TruthChain",
        CONTRACT_ADDRESS
    );

    console.log("\n======================================");
    console.log("TruthChain Interaction Started");
    console.log("======================================\n");

    //----------------------------------------------------------
    // Register Publisher
    //----------------------------------------------------------

    console.log("Registering Publisher...");

    await (
        await truthChain
            .connect(publisher)
            .registerPublisher()
    ).wait();

    console.log("Publisher Registered\n");

    //----------------------------------------------------------
    // Register Fact Checker
    //----------------------------------------------------------

    console.log("Registering Fact Checker...");

    await (
        await truthChain
            .connect(factChecker)
            .registerFactChecker()
    ).wait();

    console.log("Fact Checker Registered\n");

    //----------------------------------------------------------
    // Register Expert
    //----------------------------------------------------------

    console.log("Registering Expert...");

    // Technology = 4
    await (
        await truthChain
            .connect(expert)
            .registerExpert(4)
    ).wait();

    console.log("Expert Registered\n");

    //----------------------------------------------------------
    // Submit News
    //----------------------------------------------------------

    console.log("Submitting News...");

    await (
        await truthChain
            .connect(publisher)
            .submitNews(
                "AI can predict earthquakes",
                "QmTruthChainHash001",
                3
            )
    ).wait();

    console.log("News Submitted\n");

    //----------------------------------------------------------
    // Upload Evidence
    //----------------------------------------------------------

    console.log("Uploading Evidence...");

    await (
        await truthChain
            .connect(publisher)
            .uploadEvidence(
                1,
                "QmEvidence001",
                "proof.pdf",
                3
            )
    ).wait();

    console.log("Evidence Uploaded\n");

    //----------------------------------------------------------
    // Community Vote
    //----------------------------------------------------------

    console.log("Casting Vote...");

    await (
        await truthChain
            .connect(factChecker)
            .castVote(
                1,
                true
            )
    ).wait();

    console.log("Vote Cast\n");

    //----------------------------------------------------------
    // Expert Review
    //----------------------------------------------------------

    console.log("Submitting Expert Review...");

    await (
        await truthChain
            .connect(expert)
            .submitExpertReview(
                1,
                true,
                95,
                "Verified from multiple trusted sources."
            )
    ).wait();

    console.log("Expert Review Submitted\n");

    //----------------------------------------------------------
    // AI Verification
    //----------------------------------------------------------

    console.log("Submitting AI Result...");

    await (
        await truthChain
            .submitAIResult(
                1,
                90
            )
    ).wait();

    console.log("AI Result Submitted\n");

    //----------------------------------------------------------
    // Calculate Trust Score
    //----------------------------------------------------------

    console.log("Calculating Trust Score...");

    await (
        await truthChain
            .calculateTrustScore(1)
    ).wait();

    console.log("Trust Score Calculated\n");

    //----------------------------------------------------------
    // Final Verification
    //----------------------------------------------------------

    console.log("Finalizing Verification...");

    await (
        await truthChain
            .finalizeVerification(1)
    ).wait();

    console.log("Verification Completed\n");
    console.log("\nInteraction completed successfully.");

}

main().catch((err) => {
    console.error(err);
    process.exitCode = 1;
});