# StacksVault Protocol (SVP)

**Bitcoin Layer 2 Yield Farming & DAO Governance**

---

## 📖 Overview

StacksVault Protocol (SVP) is a **Bitcoin Layer 2 yield farming and governance protocol** built on the **Stacks blockchain**. It enables **STX holders** to stake tokens, earn **tiered rewards**, and participate in **community-driven governance** secured by Bitcoin finality.

By combining automated yield strategies, a structured tier system, and decentralized governance, SVP establishes a **sustainable, Bitcoin-secured DeFi ecosystem**.

---

## ✨ Key Features

* **Multi-Tier STX Staking**
  Dynamic APY and multipliers based on lock duration and stake size.

* **Reward Mechanics**

  * Base reward rate with compounding interest.
  * Lock-based reward multipliers (30 / 60 days).
  * Tier-based multipliers (Bronze, Silver, Gold).

* **Governance via VAULT Token**

  * Proposal creation with voting power proportional to stake & VAULT tokens.
  * On-chain voting and execution with minimum quorum requirements.

* **Security Systems**

  * Emergency pause mechanism.
  * Cooldown periods for safe unstaking.
  * Transparent tier-level configuration stored on-chain.

* **Bitcoin Settlement via Stacks**
  Yield operations and governance are secured by **Bitcoin’s proof-of-work finality** through the Stacks Layer 2 architecture.

---

## 🏗️ System Architecture

The protocol is implemented as a **Clarity smart contract** on Stacks, with the following main components:

### 1. **Token Layer**

* `VAULT-TOKEN` fungible token minted as staking rewards.
* Used for voting power and DAO governance.

### 2. **Staking Layer**

* Manages user staking positions (`StakingPositions`).
* Tracks stake amount, lock duration, cooldowns, and accumulated rewards.
* Handles reward distribution logic with tier and lock multipliers.

### 3. **User Portfolio Layer**

* `UserPositions` map tracks:

  * STX staked
  * VAULT tokens earned
  * Voting power
  * Tier level
  * Reward multiplier

### 4. **Tier System**

* Predefined **Bronze, Silver, and Gold tiers** with increasing benefits.
* Defined in `TierLevels` with reward multipliers and feature toggles.

### 5. **Governance Layer**

* `Proposals` map stores DAO proposals.
* Lifecycle:

  1. Proposal creation by users with sufficient voting power.
  2. Voting (`for` / `against`) by eligible stakers.
  3. Proposal execution if quorum is reached before expiration.

### 6. **Protocol Control**

* Admin controls for pausing/resuming the protocol.
* Emergency mode variables to mitigate risks.

---

## 🔄 Data Flow

1. **Staking**

   * User stakes STX → Contract transfers STX → Updates `StakingPositions` and `UserPositions`.
   * Tier and lock multipliers are applied dynamically.

2. **Reward Accumulation**

   * Rewards calculated per block via `calculate-rewards`.
   * Compound mechanics ensure exponential growth over time.

3. **Unstaking**

   * User initiates cooldown → waits required period → completes unstake → STX returned.

4. **Governance**

   * Eligible users create proposals.
   * Community votes with proportional voting power.
   * If quorum is reached, proposals execute governance actions.

---

## 📜 Contract Architecture

* **Constants & Errors**: Protocol owner, error codes, base reward rates.

* **State Variables**: Contract pause state, STX pool, reward parameters.

* **Maps**:

  * `UserPositions`: Tracks each user’s portfolio.
  * `StakingPositions`: Active staking details.
  * `TierLevels`: Tier reward configurations.
  * `Proposals`: DAO governance proposals.

* **Public Functions**:

  * `stake-stx`, `initiate-unstake`, `complete-unstake`
  * `create-proposal`, `vote-on-proposal`
  * `pause-contract`, `resume-contract`

* **Private Helpers**:

  * `get-tier-info`
  * `calculate-lock-multiplier`
  * `calculate-rewards`
  * Validation utilities (lock periods, proposal length, etc.)

---

## 🚀 Getting Started

### Prerequisites

* [Stacks CLI](https://docs.stacks.co/understand-stacks/cli) installed.
* Local DevNet or Testnet running.

### Deployment

```bash
stx deploy clarity/contracts/stacks-vault.clar --network testnet
```

### Interactions

* **Stake STX**:

  ```clarity
  (contract-call? .stacks-vault stake-stx u1000000 u4320)
  ```

* **Create Proposal**:

  ```clarity
  (contract-call? .stacks-vault create-proposal "Enable Tier 4 Rewards" u1440)
  ```

* **Vote**:

  ```clarity
  (contract-call? .stacks-vault vote-on-proposal u1 true)
  ```

---

## 🔐 Security Considerations

* Protocol includes **pause/resume controls** for emergencies.
* **Cooldown-based unstaking** prevents instant withdrawals during governance or attack scenarios.
* Tier system and voting quorum thresholds prevent **whale manipulation**.

---

## 📅 Roadmap

* ✅ Tiered staking & rewards
* ✅ On-chain governance with VAULT token
* ⏳ DAO treasury integration
* ⏳ Cross-chain yield strategies (Bitcoin-native vaults)

---

## 📄 License

MIT License © 2025 StacksVault Contributors
