# TruthChain-X Testing

Smart contract, test suite, and scripts for **TruthChain-X**, a blockchain-based fake news verification and credibility scoring platform built on Ethereum.

Main project: [TruthChain-X](https://github.com/SATYAM-SHARMA-07/TruthChain-X)

![Solidity](https://img.shields.io/badge/Solidity-0.8.24-363636?style=for-the-badge&logo=solidity)
![Hardhat](https://img.shields.io/badge/Hardhat-2.x-FFF100?style=for-the-badge)
![Tests](https://img.shields.io/badge/Tests-36%20passing-brightgreen?style=for-the-badge)

---

## Contents

| File | Description |
| :--- | :--- |
| `TruthChain.sol` | Main smart contract |
| `TruthChain.test.js` | 36 test cases written with Mocha and Chai |
| `deploy.js` | Deploys the contract |
| `interact.js` | Runs a full verification cycle on a local network |

---

## Getting Started

### Prerequisites

- Node.js and npm
- Git

### 1. Clone and install

```bash
git clone <this-repository-url>
cd TruthChain-X-Testing
npm init -y
npm install --save-dev hardhat@2.30.0 @nomicfoundation/hardhat-toolbox@6.1.2
```

### 2. Arrange the files for Hardhat

```bash
mkdir -p contracts test scripts
cp TruthChain.sol contracts/
cp TruthChain.test.js test/
cp deploy.js interact.js scripts/
```

### 3. Add the configuration files

`hardhat.config.js`

```js
require("@nomicfoundation/hardhat-toolbox");

module.exports = {
  solidity: {
    version: "0.8.24",
    settings: { optimizer: { enabled: true, runs: 200 } },
  },
  gasReporter: { enabled: true },
};
```

`.solcover.js` (needed for coverage, to avoid a "stack too deep" compile error)

```js
module.exports = { configureYulOptimizer: true };
```

### 4. Run the tests

```bash
npx hardhat test
npx hardhat coverage
```

### 5. Deploy and interact

Start a local node and keep it running:

```bash
npx hardhat node
```

In a second terminal:

```bash
npx hardhat run scripts/deploy.js --network localhost
npx hardhat run scripts/interact.js --network localhost
```

`interact.js` uses the address `0x5FbDB2315678afecb367f032d93F642f64180aa3`, which is the first deployment on a fresh Hardhat node. If your address differs, update `CONTRACT_ADDRESS` in the script.

---

## Test Results

| Test Group | Tests |
| :--- | :---: |
| Deployment | 2 |
| User Registration | 6 |
| News Submission | 3 |
| Evidence Upload | 2 |
| Community Voting | 4 |
| Expert Review | 1 |
| AI Verification | 2 |
| Trust Score | 2 |
| Final Verification | 1 |
| Appeals | 2 |
| Reward System | 2 |
| Analytics | 2 |
| View Functions | 4 |
| Propagation Risk | 1 |
| Security Checks | 2 |
| **Total (all passing)** | **36** |

### Coverage

| Statements | Branches | Functions | Lines |
| :---: | :---: | :---: | :---: |
| 82.35% | 56.90% | 88.24% | 81.42% |

---

## How the Contract Works

### Roles

| Role | Starting Reputation | Main Actions |
| :--- | :---: | :--- |
| Publisher | 50 | Submit news, upload evidence, create appeals |
| Fact Checker | 60 | Vote on news |
| Expert | 75 | Vote, and review news in their own domain |
| Owner | — | Submit AI results, finalize, resolve appeals, grant rewards |

### Verification Flow

1. A publisher submits a title, IPFS hash, and category.
2. Fact checkers and experts vote within 3 days.
3. An expert from the matching domain submits a review.
4. The owner submits the AI confidence score.
5. The owner finalizes the result, which calculates the Trust Score and updates the publisher's reputation.

### Trust Score

```text
Trust Score = (Community × 30 + Expert × 30 + Reputation × 20 + AI × 20) / 100
```

- **Community:** weighted share of positive votes (50 if there are no votes)
- **Expert:** average expert confidence (50 if there are no reviews)
- **Reputation:** publisher's current reputation
- **AI:** AI confidence score (0 if not submitted)

A score of **70 or higher** marks the news as Verified (reputation +2). A lower score marks it as Rejected (reputation −3).

### Vote Weight

| Voter | Weight |
| :--- | :--- |
| Expert | `6 + reputation / 20` |
| Fact Checker | `4 + reputation / 25` |

### Confidence Labels

| Score | Label |
| :---: | :--- |
| 90–100 | Highly Trustworthy |
| 75–89 | Trustworthy |
| 60–74 | Uncertain |
| 40–59 | Suspicious |
| Below 40 | Fake |

### Category and Domain Values

| Name | `NewsCategory` | `ExpertDomain` |
| :--- | :---: | :---: |
| Politics | 0 | 1 |
| Health | 1 | 2 |
| Finance | 2 | 3 |
| Technology | 3 | 4 |
| Sports | 4 | 5 |
| Education | 5 | 6 |
| Environment | 6 | 7 |
| Crime | 7 | 8 |
| Entertainment | 8 | 9 |

### Other Rules

- A publisher must wait 30 minutes between submissions.
- Duplicate news is rejected using a Keccak-256 hash of the title, IPFS hash, and publisher address.
- Each user can vote only once per article.

---

## Authors

- **Satyam Sharma**
- **Arshika Singh**
