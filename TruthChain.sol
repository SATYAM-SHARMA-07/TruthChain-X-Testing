// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

/**
 * @title TruthChain-X
 * @author Satyam Sharma
 * @notice Decentralized Fake News Verification Platform
 * @dev Research Project - Ethereum + IPFS + AI + Reputation System
 */

contract TruthChain {

    //=============================================================
    //                       CUSTOM ERRORS
    //=============================================================

    error Unauthorized();
    error AlreadyRegistered();
    error NewsNotFound();
    error AlreadyVoted();
    error InvalidScore();
    error InvalidCategory();
    error InvalidNewsState();
    error DuplicateSubmission();
    error VotingClosed();
    error DeadlinePassed();
    error InvalidAddress();

    //=============================================================
    //                           OWNER
    //=============================================================

    address public immutable owner;

    constructor() {
        owner = msg.sender;
    }

    //=============================================================
    //                        ENUMS
    //=============================================================

    enum UserRole {
        None,
        Publisher,
        FactChecker,
        Expert,
        Admin
    }

    enum VerificationStage {
        Submitted,
        CommunityVoting,
        ExpertReview,
        AIReview,
        ConsensusReached,
        Verified,
        Rejected,
        Appealed
    }

    enum NewsCategory {
        Politics,
        Health,
        Finance,
        Technology,
        Sports,
        Education,
        Environment,
        Crime,
        Entertainment
    }

    enum ExpertDomain {
        None,
        Politics,
        Health,
        Finance,
        Technology,
        Sports,
        Education,
        Environment,
        Crime,
        Entertainment
    }

    enum MediaType {
        Image,
        Video,
        Audio,
        PDF,
        Document,
        Website
    }

    enum ConfidenceLabel {
        Fake,
        Suspicious,
        Uncertain,
        Trustworthy,
        HighlyTrustworthy
    }

    //=============================================================
    //                       STRUCTS
    //=============================================================

    struct News {

        uint256 id;

        string title;

        string ipfsHash;

        address publisher;

        NewsCategory category;

        uint256 submittedAt;

        uint256 votingDeadline;

        VerificationStage stage;

        uint256 trustScore;

        uint8 aiConfidence;

        bool aiVerified;

        bool finalized;

        bool exists;

    }

    struct Reputation {

        uint256 score;

        uint256 verifiedNews;

        uint256 fakeNews;

        uint256 reports;

        uint256 appealsWon;

        uint256 appealsLost;

        uint256 votesCast;

        uint256 accuracy;

        uint256 lastUpdated;

    }

    struct Vote {

        address voter;

        bool authentic;

        uint256 weight;

        uint256 timestamp;

    }

    struct ExpertReview {

        address expert;

        ExpertDomain domain;

        uint8 confidence;

        bool authentic;

        string remarks;

        uint256 timestamp;

    }

    struct Evidence {

        string ipfsHash;

        string fileName;

        MediaType mediaType;

        address uploadedBy;

        uint256 uploadedAt;

    }

    struct Appeal {

        address requester;

        string reason;

        uint256 timestamp;

        bool resolved;

        bool accepted;

    }

    struct ReputationHistory {

        uint256 previousScore;

        uint256 newScore;

        string reason;

        uint256 timestamp;

    }

    //=============================================================
    //                       EVENTS
    //=============================================================

    event UserRegistered(
        address indexed user,
        UserRole role
    );

    event ExpertRegistered(
        address indexed expert,
        ExpertDomain domain
    );

    event NewsSubmitted(
        uint256 indexed newsId,
        address indexed publisher
    );

    event VoteCast(
        uint256 indexed newsId,
        address indexed voter,
        bool authentic,
        uint256 weight
    );

    event ExpertReviewSubmitted(
        uint256 indexed newsId,
        address indexed expert
    );

    event AIResultSubmitted(
        uint256 indexed newsId,
        uint8 confidence
    );

    event TrustScoreUpdated(
        uint256 indexed newsId,
        uint256 score
    );

    event ReputationUpdated(
        address indexed publisher,
        uint256 newScore
    );

    event VerificationCompleted(
        uint256 indexed newsId,
        VerificationStage stage
    );

    event AppealCreated(
        uint256 indexed newsId,
        address indexed requester
    );

    event RewardGranted(
        address indexed verifier,
        uint256 amount
    );

    //=============================================================
    //                  STATE VARIABLES
    //=============================================================

    uint256 public newsCounter;

    uint256 public votingDuration = 3 days;

    uint256 public minimumTrustScore = 70;

    //=============================================================
    //                       MAPPINGS
    //=============================================================

    mapping(address => UserRole) public userRoles;

    mapping(address => ExpertDomain) public expertDomains;

    mapping(address => Reputation) public reputations;

    mapping(uint256 => News) public newsDatabase;

    mapping(uint256 => Vote[]) internal votes;

    mapping(uint256 => ExpertReview[]) internal expertReviews;

    mapping(uint256 => Evidence[]) internal evidences;

    mapping(uint256 => Appeal[]) internal appeals;

    mapping(address => ReputationHistory[]) internal reputationHistory;

    mapping(uint256 => mapping(address => bool)) public hasVoted;

    mapping(bytes32 => bool) public newsHashExists;

    mapping(address => uint256) public verifierRewards;

    mapping(address => uint256) public lastSubmissionTime;

        //=============================================================
    //                        MODIFIERS
    //=============================================================

    modifier onlyOwner() {
        if (msg.sender != owner) revert Unauthorized();
        _;
    }

    modifier onlyPublisher() {
        if (userRoles[msg.sender] != UserRole.Publisher)
            revert Unauthorized();
        _;
    }

    modifier onlyFactChecker() {
        if (userRoles[msg.sender] != UserRole.FactChecker)
            revert Unauthorized();
        _;
    }

    modifier onlyExpert() {
        if (userRoles[msg.sender] != UserRole.Expert)
            revert Unauthorized();
        _;
    }

    modifier newsExists(uint256 newsId) {
        if (!newsDatabase[newsId].exists)
            revert NewsNotFound();
        _;
    }

    //=============================================================
    //                  USER REGISTRATION
    //=============================================================

    function registerPublisher() external {

        if(userRoles[msg.sender] != UserRole.None)
            revert AlreadyRegistered();

        userRoles[msg.sender] = UserRole.Publisher;

        reputations[msg.sender] = Reputation({

            score : 50,

            verifiedNews : 0,

            fakeNews : 0,

            reports : 0,

            appealsWon : 0,

            appealsLost : 0,

            votesCast : 0,

            accuracy : 100,

            lastUpdated : block.timestamp

        });

        emit UserRegistered(
            msg.sender,
            UserRole.Publisher
        );
    }


    function registerFactChecker() external {

        if(userRoles[msg.sender] != UserRole.None)
            revert AlreadyRegistered();

        userRoles[msg.sender] = UserRole.FactChecker;

        reputations[msg.sender].score = 60;

        reputations[msg.sender].accuracy = 100;

        reputations[msg.sender].lastUpdated =
            block.timestamp;

        emit UserRegistered(
            msg.sender,
            UserRole.FactChecker
        );
    }


    function registerExpert(
        ExpertDomain domain
    )
        external
    {

        if(userRoles[msg.sender] != UserRole.None)
            revert AlreadyRegistered();

        if(domain == ExpertDomain.None)
            revert InvalidCategory();

        userRoles[msg.sender] = UserRole.Expert;

        expertDomains[msg.sender] = domain;

        reputations[msg.sender].score = 75;

        reputations[msg.sender].accuracy = 100;

        reputations[msg.sender].lastUpdated =
            block.timestamp;

        emit UserRegistered(
            msg.sender,
            UserRole.Expert
        );

        emit ExpertRegistered(
            msg.sender,
            domain
        );
    }


    //=============================================================
    //                  NEWS SUBMISSION
    //=============================================================

    function submitNews(

        string calldata title,

        string calldata ipfsHash,

        NewsCategory category

    )

        external

        onlyPublisher

    {

        // Anti Spam

        require(

            block.timestamp >=
            lastSubmissionTime[msg.sender] + 30 minutes,

            "Please wait before submitting again"

        );

        bytes32 uniqueHash = keccak256(

            abi.encodePacked(

                title,

                ipfsHash,

                msg.sender

            )

        );

        if(newsHashExists[uniqueHash])
            revert DuplicateSubmission();

        newsHashExists[uniqueHash] = true;

        newsCounter++;

        newsDatabase[newsCounter] = News({

            id : newsCounter,

            title : title,

            ipfsHash : ipfsHash,

            publisher : msg.sender,

            category : category,

            submittedAt : block.timestamp,

            votingDeadline :

                block.timestamp +

                votingDuration,

            stage :

                VerificationStage.CommunityVoting,

            trustScore : 50,

            aiConfidence : 0,

            aiVerified : false,

            finalized : false,

            exists : true

        });

        lastSubmissionTime[msg.sender] =
            block.timestamp;

        emit NewsSubmitted(
            newsCounter,
            msg.sender
        );

    }


    //=============================================================
    //                EVIDENCE MANAGEMENT
    //=============================================================

    function uploadEvidence(

        uint256 newsId,

        string calldata hash,

        string calldata fileName,

        MediaType mediaType

    )

        external

        newsExists(newsId)

    {

        evidences[newsId].push(

            Evidence({

                ipfsHash : hash,

                fileName : fileName,

                mediaType : mediaType,

                uploadedBy : msg.sender,

                uploadedAt : block.timestamp

            })

        );

    }


    //=============================================================
    //                  BASIC VIEW FUNCTIONS
    //=============================================================

    function getNews(

        uint256 newsId

    )

        external

        view

        newsExists(newsId)

        returns(

            News memory

        )

    {

        return newsDatabase[newsId];

    }


    function getEvidenceCount(

        uint256 newsId

    )

        external

        view

        returns(

            uint256

        )

    {

        return evidences[newsId].length;

    }


    function getVoteCount(

        uint256 newsId

    )

        external

        view

        returns(

            uint256

        )

    {

        return votes[newsId].length;

    }


    function getExpertReviewCount(

        uint256 newsId

    )

        external

        view

        returns(

            uint256

        )

    {

        return expertReviews[newsId].length;

    }

        //=============================================================
    //                  INTERNAL HELPER FUNCTIONS
    //=============================================================

    function _voteWeight(
        address user
    )
        internal
        view
        returns(uint256)
    {
        UserRole role = userRoles[user];

        if(role == UserRole.Expert)
            return 6 + reputations[user].score / 20;

        if(role == UserRole.FactChecker)
            return 4 + reputations[user].score / 25;

        if(role == UserRole.Publisher)
            return 2 + reputations[user].score / 30;

        return 1;
    }

    function _categoryMatchesDomain(
    NewsCategory category,
    ExpertDomain domain
)
    internal
    pure
    returns(bool)
{
    if(domain == ExpertDomain.None) return false;
    return uint8(category) + 1 == uint8(domain);
}

    //=============================================================
    //                  COMMUNITY VOTING
    //=============================================================

    function castVote(
    uint256 newsId,
    bool authentic
)
    external
    newsExists(newsId)
{
    // Only Fact Checkers and Experts can vote
    if (
        userRoles[msg.sender] != UserRole.FactChecker &&
        userRoles[msg.sender] != UserRole.Expert
    ) {
        revert Unauthorized();
    }

    News storage article = newsDatabase[newsId];

    // Voting only during Community Voting stage
    if (article.stage != VerificationStage.CommunityVoting) {
        revert InvalidNewsState();
    }

    // Voting deadline check
    if (block.timestamp > article.votingDeadline) {
        revert VotingClosed();
    }

    // Prevent duplicate votes
    if (hasVoted[newsId][msg.sender]) {
        revert AlreadyVoted();
    }

    // Calculate vote weight
    uint256 weight = _voteWeight(msg.sender);

    votes[newsId].push(
        Vote({
            voter: msg.sender,
            authentic: authentic,
            weight: weight,
            timestamp: block.timestamp
        })
    );

    hasVoted[newsId][msg.sender] = true;

    // Increase voting statistics
    reputations[msg.sender].votesCast++;

    emit VoteCast(
        newsId,
        msg.sender,
        authentic,
        weight
    );
}

    //=============================================================
    //                  EXPERT REVIEW
    //=============================================================

    function submitExpertReview(

        uint256 newsId,

        bool authentic,

        uint8 confidence,

        string calldata remarks

    )

        external

        onlyExpert

        newsExists(newsId)

    {

        if(confidence > 100)
            revert InvalidScore();

        News storage article =
            newsDatabase[newsId];

        if(

            !_categoryMatchesDomain(

                article.category,

                expertDomains[msg.sender]

            )

        ){

            revert InvalidCategory();

        }

        article.stage =
            VerificationStage.ExpertReview;

        expertReviews[newsId].push(

            ExpertReview({

                expert : msg.sender,

                domain :
                    expertDomains[msg.sender],

                confidence : confidence,

                authentic : authentic,

                remarks : remarks,

                timestamp : block.timestamp

            })

        );

        emit ExpertReviewSubmitted(
            newsId,
            msg.sender
        );
    }

    //=============================================================
    //                  AI VERIFICATION
    //=============================================================

    function submitAIResult(

        uint256 newsId,

        uint8 confidence

    )

        external

        onlyOwner

        newsExists(newsId)

    {

        if(confidence > 100)
            revert InvalidScore();

        News storage article =
            newsDatabase[newsId];

        article.aiConfidence = confidence;

        article.aiVerified = true;

        article.stage =
            VerificationStage.AIReview;

        emit AIResultSubmitted(
            newsId,
            confidence
        );

    }

    //=============================================================
    //                TRUST SCORE ENGINE
    //=============================================================

    function calculateTrustScore(

        uint256 newsId

    )

        public

        newsExists(newsId)

    {

        News storage article =
            newsDatabase[newsId];

        uint256 communityPositive;
        uint256 communityWeight;

        Vote[] storage v =
            votes[newsId];

        for(uint i=0;i<v.length;i++){

            communityWeight +=
                v[i].weight;

            if(v[i].authentic){

                communityPositive +=
                    v[i].weight;

            }

        }

        uint256 communityScore = 50;

        if(communityWeight>0){

            communityScore =
                (communityPositive*100)
                /communityWeight;

        }

        ExpertReview[] storage reviews =
            expertReviews[newsId];

        uint256 totalConfidence;

        uint256 positiveExperts;

        for(uint i=0;i<reviews.length;i++){

            totalConfidence +=
                reviews[i].confidence;

            if(reviews[i].authentic){

                positiveExperts++;

            }

        }

        uint256 expertScore = 50;

        if(reviews.length>0){

            expertScore =
                totalConfidence /
                reviews.length;

        }

        uint256 reputationScore =
            reputations[
                article.publisher
            ].score;

        uint256 aiScore =
            article.aiConfidence;

        // Final Formula

        uint256 finalScore =

            (

                communityScore * 30 +

                expertScore * 30 +

                reputationScore * 20 +

                aiScore * 20

            ) /100;

        article.trustScore =
            finalScore;

        article.stage =
            VerificationStage.ConsensusReached;

        emit TrustScoreUpdated(
            newsId,
            finalScore
        );

    }

    //=============================================================
    //            CONFIDENCE LABEL
    //=============================================================

    function getConfidenceLabel(

        uint256 newsId

    )

        public

        view

        returns(

            ConfidenceLabel

        )

    {

        uint score =
            newsDatabase[newsId]
            .trustScore;

        if(score>=90)

            return
                ConfidenceLabel
                .HighlyTrustworthy;

        if(score>=75)

            return
                ConfidenceLabel
                .Trustworthy;

        if(score>=60)

            return
                ConfidenceLabel
                .Uncertain;

        if(score>=40)

            return
                ConfidenceLabel
                .Suspicious;

        return
            ConfidenceLabel
            .Fake;

    }

        //=============================================================
    //                REPUTATION ENGINE
    //=============================================================

    function updatePublisherReputation(
        uint256 newsId
    )
        public
        onlyOwner
        newsExists(newsId)
    {

        News storage article = newsDatabase[newsId];

        address publisher = article.publisher;

        Reputation storage rep = reputations[publisher];

        uint256 oldScore = rep.score;

        if(article.trustScore >= minimumTrustScore){

            rep.verifiedNews++;

            if(rep.score < 100){

                rep.score += 2;

            }

        }
        else{

            rep.fakeNews++;

            if(rep.score >= 3){

                rep.score -= 3;

            }

        }

        rep.lastUpdated = block.timestamp;

        reputationHistory[publisher].push(

            ReputationHistory({

                previousScore: oldScore,

                newScore: rep.score,

                reason: "Verification Result",

                timestamp: block.timestamp

            })

        );

        emit ReputationUpdated(
            publisher,
            rep.score
        );

    }

    //=============================================================
    //                  FINAL VERIFICATION
    //=============================================================

    function finalizeVerification(
        uint256 newsId
    )
        external
        onlyOwner
        newsExists(newsId)
    {

        News storage article = newsDatabase[newsId];

        require(
            !article.finalized,
            "Already finalized"
        );

        calculateTrustScore(newsId);

        updatePublisherReputation(newsId);

        article.finalized = true;

        if(article.trustScore >= minimumTrustScore){

            article.stage =
                VerificationStage.Verified;

        }
        else{

            article.stage =
                VerificationStage.Rejected;

        }

        emit VerificationCompleted(
            newsId,
            article.stage
        );

    }

    //=============================================================
    //                      APPEALS
    //=============================================================

    function createAppeal(

        uint256 newsId,

        string calldata reason

    )

        external

        newsExists(newsId)

    {

        require(

            msg.sender ==
            newsDatabase[newsId].publisher,

            "Only publisher"

        );

        appeals[newsId].push(

            Appeal({

                requester: msg.sender,

                reason: reason,

                timestamp: block.timestamp,

                resolved: false,

                accepted: false

            })

        );

        newsDatabase[newsId].stage =
            VerificationStage.Appealed;

        emit AppealCreated(
            newsId,
            msg.sender
        );

    }

    function resolveAppeal(

        uint256 newsId,

        uint256 appealIndex,

        bool accepted

    )

        external

        onlyOwner

    {

        Appeal storage app =

            appeals[newsId][appealIndex];

        app.resolved = true;

        app.accepted = accepted;

        address publisher =
            newsDatabase[newsId].publisher;

        if(accepted){

            reputations[publisher]
                .appealsWon++;

        }
        else{

            reputations[publisher]
                .appealsLost++;

        }

    }

    //=============================================================
    //                  REWARD SYSTEM
    //=============================================================

    function rewardVerifier(

        address verifier,

        uint256 amount

    )

        external

        onlyOwner

    {

        verifierRewards[verifier] += amount;

        emit RewardGranted(
            verifier,
            amount
        );

    }

    //=============================================================
    //              PROPAGATION RISK
    //=============================================================

    function calculatePropagationRisk(

        uint256 newsId

    )

        public

        view

        returns(string memory)

    {

        uint256 score =
            newsDatabase[newsId].trustScore;

        uint256 voteCount =
            votes[newsId].length;

        if(score >= 85){

            return "Very Low";

        }

        if(score >= 70){

            return "Low";

        }

        if(score >= 50){

            if(voteCount > 50){

                return "Medium";

            }

            return "Moderate";

        }

        if(voteCount > 100){

            return "Critical";

        }

        return "High";

    }

    //=============================================================
    //                  ANALYTICS
    //=============================================================

    function getPublisherStatistics(

        address publisher

    )

        external

        view

        returns(

            Reputation memory

        )

    {

        return reputations[publisher];

    }

    function getReputationHistory(

        address publisher

    )

        external

        view

        returns(

            ReputationHistory[] memory

        )

    {

        return reputationHistory[publisher];

    }

    function getAppeals(

        uint256 newsId

    )

        external

        view

        returns(

            Appeal[] memory

        )

    {

        return appeals[newsId];

    }

    function getEvidence(

        uint256 newsId

    )

        external

        view

        returns(

            Evidence[] memory

        )

    {

        return evidences[newsId];

    }

    function getVotes(

        uint256 newsId

    )

        external

        view

        returns(

            Vote[] memory

        )

    {

        return votes[newsId];

    }

    function getExpertReviews(

        uint256 newsId

    )

        external

        view

        returns(

            ExpertReview[] memory

        )

    {

        return expertReviews[newsId];

    }

}