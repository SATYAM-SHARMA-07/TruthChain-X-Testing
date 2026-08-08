const { expect } = require("chai");
const { ethers } = require("hardhat");
describe("TruthChain Smart Contract", function () {
    let truthChain;
    let owner;
    let publisher;
    let factChecker;
    let expert;
    let user;
    beforeEach(async function () {
        [owner, publisher, factChecker, expert, user] =
            await ethers.getSigners();
        const TruthChain = await ethers.getContractFactory("TruthChain");
        truthChain = await TruthChain.deploy();
        await truthChain.waitForDeployment();
    });

    // ============================================================
    // Deployment
    // ============================================================

    describe("Deployment", function () {
        it("Should deploy successfully", async function () {
            expect(await truthChain.getAddress()).to.not.equal(
                ethers.ZeroAddress
            );
        });

        it("Should assign contract owner correctly", async function () {
            expect(await truthChain.owner()).to.equal(owner.address);

        });

    });

    // ============================================================
    // User Registration
    // ============================================================

    describe("User Registration", function () {

        it("Register Publisher", async function () {

            await truthChain
                .connect(publisher)
                .registerPublisher();

            expect(
                await truthChain.userRoles(publisher.address)
            ).to.equal(1n);

        });

        it("Register Fact Checker", async function () {

            await truthChain
                .connect(factChecker)
                .registerFactChecker();

            expect(
                await truthChain.userRoles(factChecker.address)
            ).to.equal(2n);

        });

        it("Register Expert", async function () {

            await truthChain
                .connect(expert)
                .registerExpert(1);

            expect(
                await truthChain.userRoles(expert.address)
            ).to.equal(3n);

        });

        it("Duplicate Publisher Registration Should Fail", async function () {

            await truthChain
                .connect(publisher)
                .registerPublisher();

            await expect(

                truthChain
                    .connect(publisher)
                    .registerPublisher()

            ).to.be.revertedWithCustomError(
                truthChain,
                "AlreadyRegistered"
            );

        });

        it("Duplicate Fact Checker Registration Should Fail", async function () {

            await truthChain
                .connect(factChecker)
                .registerFactChecker();

            await expect(

                truthChain
                    .connect(factChecker)
                    .registerFactChecker()

            ).to.be.revertedWithCustomError(
                truthChain,
                "AlreadyRegistered"
            );

        });

        it("Duplicate Expert Registration Should Fail", async function () {

            await truthChain
                .connect(expert)
                .registerExpert(1);

            await expect(

                truthChain
                    .connect(expert)
                    .registerExpert(1)

            ).to.be.revertedWithCustomError(
                truthChain,
                "AlreadyRegistered"
            );

        });

    });

        // ============================================================
    // NEWS SUBMISSION
    // ============================================================

    describe("News Submission", function () {

        beforeEach(async function () {

            await truthChain
                .connect(publisher)
                .registerPublisher();

        });

        it("Publisher should submit news successfully", async function () {

            await truthChain
                .connect(publisher)
                .submitNews(
                    "AI Predicts Earthquakes",
                    "QmNewsHash001",
                    3
                );

            expect(
                await truthChain.newsCounter()
            ).to.equal(1n);

        });

        it("Non Publisher cannot submit news", async function () {

            await expect(

                truthChain
                    .connect(user)
                    .submitNews(
                        "Fake News",
                        "QmHash",
                        1
                    )

            ).to.be.revertedWithCustomError(
                truthChain,
                "Unauthorized"
            );

        });

        it("News should be stored correctly", async function () {

            await truthChain
                .connect(publisher)
                .submitNews(
                    "Blockchain News",
                    "QmABC123",
                    3
                );

            const article =
                await truthChain.getNews(1);

            expect(article.id).to.equal(1n);

            expect(article.title)
                .to.equal("Blockchain News");

            expect(article.ipfsHash)
                .to.equal("QmABC123");

            expect(article.publisher)
                .to.equal(publisher.address);

        });

    });

    // ============================================================
    // EVIDENCE MANAGEMENT
    // ============================================================

    describe("Evidence Upload", function () {

        beforeEach(async function () {

            await truthChain
                .connect(publisher)
                .registerPublisher();

            await truthChain
                .connect(publisher)
                .submitNews(
                    "AI News",
                    "QmEvidenceNews",
                    3
                );

        });

        it("Upload Evidence", async function () {

            await truthChain
                .connect(publisher)
                .uploadEvidence(
                    1,
                    "QmEvidence001",
                    "proof.pdf",
                    3
                );

            expect(

                await truthChain
                    .getEvidenceCount(1)

            ).to.equal(1n);

        });

        it("Uploading evidence to invalid news should fail", async function () {

            await expect(

                truthChain
                    .connect(publisher)
                    .uploadEvidence(
                        10,
                        "Hash",
                        "doc.pdf",
                        3
                    )

            ).to.be.revertedWithCustomError(
                truthChain,
                "NewsNotFound"
            );

        });

    });

    // ============================================================
    // COMMUNITY VOTING
    // ============================================================

    describe("Community Voting", function () {

        beforeEach(async function () {

            await truthChain
                .connect(publisher)
                .registerPublisher();

            await truthChain
                .connect(factChecker)
                .registerFactChecker();

            await truthChain
                .connect(expert)
                .registerExpert(4);

            await truthChain
                .connect(publisher)
                .submitNews(
                    "Blockchain Security",
                    "QmVoteHash",
                    3
                );

        });

        it("Fact Checker should vote", async function () {

            await truthChain
                .connect(factChecker)
                .castVote(
                    1,
                    true
                );

            expect(

                await truthChain
                    .getVoteCount(1)

            ).to.equal(1n);

        });

        it("Expert should vote", async function () {

            await truthChain
                .connect(expert)
                .castVote(
                    1,
                    true
                );

            expect(

                await truthChain
                    .getVoteCount(1)

            ).to.equal(1n);

        });

        it("Duplicate vote should fail", async function () {

            await truthChain
                .connect(factChecker)
                .castVote(
                    1,
                    true
                );

            await expect(

                truthChain
                    .connect(factChecker)
                    .castVote(
                        1,
                        true
                    )

            ).to.be.revertedWithCustomError(
                truthChain,
                "AlreadyVoted"
            );

        });

        it("Normal user cannot vote", async function () {

            await expect(

                truthChain
                    .connect(user)
                    .castVote(
                        1,
                        true
                    )

            ).to.be.revertedWithCustomError(
                truthChain,
                "Unauthorized"
            );

        });

    });

    // ============================================================
    // EXPERT REVIEW
    // ============================================================

    describe("Expert Review", function () {

        beforeEach(async function () {

            await truthChain
                .connect(publisher)
                .registerPublisher();

            await truthChain
                .connect(expert)
                .registerExpert(4);

            await truthChain
                .connect(publisher)
                .submitNews(
                    "AI News",
                    "QmReview",
                    3
                );

        });

        it("Expert submits review", async function () {

            await truthChain
                .connect(expert)
                .submitExpertReview(
                    1,
                    true,
                    95,
                    "Verified"
                );

            expect(

                await truthChain
                    .getExpertReviewCount(1)

            ).to.equal(1n);

        });

    });

    // ============================================================
    // AI VERIFICATION
    // ============================================================

    describe("AI Verification", function () {

        beforeEach(async function () {

            await truthChain
                .connect(publisher)
                .registerPublisher();

            await truthChain
                .connect(publisher)
                .submitNews(
                    "AI Test",
                    "QmAI",
                    3
                );

        });

        it("Owner submits AI result", async function () {

            await truthChain
                .submitAIResult(
                    1,
                    92
                );

            const article =
                await truthChain.getNews(1);

            expect(article.aiVerified)
                .to.equal(true);

            expect(article.aiConfidence)
                .to.equal(92);

        });

        it("Non owner cannot submit AI result", async function () {

            await expect(

                truthChain
                    .connect(user)
                    .submitAIResult(
                        1,
                        90
                    )

            ).to.be.revertedWithCustomError(
                truthChain,
                "Unauthorized"
            );

        });

    });

    // ============================================================
// TRUST SCORE
// ============================================================

describe("Trust Score", function () {

    beforeEach(async function () {

        await truthChain.connect(publisher).registerPublisher();
        await truthChain.connect(factChecker).registerFactChecker();
        await truthChain.connect(expert).registerExpert(4);

        await truthChain
            .connect(publisher)
            .submitNews(
                "Blockchain News",
                "QmTrust",
                3
            );

        await truthChain
            .connect(factChecker)
            .castVote(
                1,
                true
            );

        await truthChain
            .connect(expert)
            .submitExpertReview(
                1,
                true,
                95,
                "Verified"
            );

        await truthChain.submitAIResult(
            1,
            90
        );

    });

    it("Should calculate trust score", async function () {

        await truthChain.calculateTrustScore(1);

        const article =
            await truthChain.getNews(1);

        expect(article.trustScore)
            .to.be.greaterThan(0n);

    });

    it("Should return confidence label", async function () {

        await truthChain.calculateTrustScore(1);

        const label =
            await truthChain.getConfidenceLabel(1);

        expect(label).to.be.lessThan(5n);

    });

});


// ============================================================
// FINAL VERIFICATION
// ============================================================

describe("Final Verification", function () {

    beforeEach(async function () {

        await truthChain.connect(publisher).registerPublisher();
        await truthChain.connect(factChecker).registerFactChecker();
        await truthChain.connect(expert).registerExpert(4);

        await truthChain
            .connect(publisher)
            .submitNews(
                "Verification",
                "QmFinal",
                3
            );

        await truthChain
            .connect(factChecker)
            .castVote(
                1,
                true
            );

        await truthChain
            .connect(expert)
            .submitExpertReview(
                1,
                true,
                90,
                "Verified"
            );

        await truthChain.submitAIResult(
            1,
            88
        );

    });

    it("Should finalize verification", async function () {

        await truthChain.finalizeVerification(1);

        const article =
            await truthChain.getNews(1);

        expect(article.finalized)
            .to.equal(true);

    });

});


// ============================================================
// APPEALS
// ============================================================

describe("Appeals", function () {

    beforeEach(async function () {

        await truthChain
            .connect(publisher)
            .registerPublisher();

        await truthChain
            .connect(publisher)
            .submitNews(
                "Appeal News",
                "QmAppeal",
                3
            );

    });

    it("Publisher creates appeal", async function () {

        await truthChain
            .connect(publisher)
            .createAppeal(
                1,
                "Need Review"
            );

        const appeals =
            await truthChain
                .getAppeals(1);

        expect(
            appeals.length
        ).to.equal(1);

    });

    it("Owner resolves appeal", async function () {

        await truthChain
            .connect(publisher)
            .createAppeal(
                1,
                "Please Review"
            );

        await truthChain.resolveAppeal(
            1,
            0,
            true
        );

        const appeals =
            await truthChain
                .getAppeals(1);

        expect(
            appeals[0].resolved
        ).to.equal(true);

    });

});

// ============================================================
// REWARD SYSTEM
// ============================================================

describe("Reward System", function () {

    it("Owner should reward verifier", async function () {

        await truthChain.rewardVerifier(
            factChecker.address,
            100
        );

        expect(
            await truthChain.verifierRewards(
                factChecker.address
            )
        ).to.equal(100n);

    });

    it("Non owner cannot reward verifier", async function () {

        await expect(

            truthChain
                .connect(user)
                .rewardVerifier(
                    factChecker.address,
                    100
                )

        ).to.be.revertedWithCustomError(
            truthChain,
            "Unauthorized"
        );

    });

});

// ============================================================
// ANALYTICS
// ============================================================

describe("Analytics", function () {

    beforeEach(async function () {

        await truthChain
            .connect(publisher)
            .registerPublisher();

    });

    it("Should return publisher statistics", async function () {

        const stats =
            await truthChain.getPublisherStatistics(
                publisher.address
            );

        expect(stats.score).to.equal(50n);

    });

    it("Reputation history should initially be empty", async function () {

        const history =
            await truthChain.getReputationHistory(
                publisher.address
            );

        expect(history.length).to.equal(0);

    });

});

// ============================================================
// VIEW FUNCTIONS
// ============================================================

describe("View Functions", function () {

    beforeEach(async function () {

        await truthChain
            .connect(publisher)
            .registerPublisher();

        await truthChain
            .connect(publisher)
            .submitNews(
                "Ethereum",
                "QmView",
                3
            );

    });

    it("Should fetch news correctly", async function () {

        const article =
            await truthChain.getNews(1);

        expect(article.title)
            .to.equal("Ethereum");

    });

    it("Evidence count should initially be zero", async function () {

        expect(
            await truthChain.getEvidenceCount(1)
        ).to.equal(0n);

    });

    it("Vote count should initially be zero", async function () {

        expect(
            await truthChain.getVoteCount(1)
        ).to.equal(0n);

    });

    it("Expert review count should initially be zero", async function () {

        expect(
            await truthChain.getExpertReviewCount(1)
        ).to.equal(0n);

    });

});

// ============================================================
// PROPAGATION RISK
// ============================================================

describe("Propagation Risk", function () {

    beforeEach(async function () {

        await truthChain
            .connect(publisher)
            .registerPublisher();

        await truthChain
            .connect(publisher)
            .submitNews(
                "Risk",
                "QmRisk",
                3
            );

    });

    it("Should return propagation risk", async function () {

        const risk =
            await truthChain.calculatePropagationRisk(1);

        expect(risk.length)
            .to.be.greaterThan(0);

    });

});

// ============================================================
// BASIC SECURITY
// ============================================================

describe("Security Checks", function () {

    it("Only owner can submit AI result", async function () {

        await truthChain
            .connect(publisher)
            .registerPublisher();

        await truthChain
            .connect(publisher)
            .submitNews(
                "AI",
                "QmAI",
                3
            );

        await expect(

            truthChain
                .connect(user)
                .submitAIResult(
                    1,
                    90
                )

        ).to.be.revertedWithCustomError(
            truthChain,
            "Unauthorized"
        );

    });

    it("Only owner can finalize verification", async function () {

        await truthChain
            .connect(publisher)
            .registerPublisher();

        await truthChain
            .connect(publisher)
            .submitNews(
                "Verify",
                "QmVerify",
                3
            );

        await expect(

            truthChain
                .connect(user)
                .finalizeVerification(1)

        ).to.be.revertedWithCustomError(
            truthChain,
            "Unauthorized"
        );
    });
});
});


