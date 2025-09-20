;; Title: StacksVault Protocol (SVP) - Bitcoin Layer 2 Yield Farming & DAO Governance
;;
;; Summary:
;; Revolutionary yield farming protocol on Bitcoin Layer 2 with tiered staking rewards,
;; community-driven governance, and Bitcoin-secured smart contract infrastructure.
;;
;; Description:
;; StacksVault empowers Bitcoin holders to maximize their yield through:
;; - Multi-tier STX staking with dynamic APY based on lock duration
;; - Community governance via VAULT token voting rights
;; - Automated reward distribution with compound interest mechanics  
;; - Emergency pause system for protocol security
;; - Seamless Bitcoin finality through Stacks Layer 2 settlement
;;
;; Built for maximum capital efficiency while maintaining Bitcoin's security guarantees.
;; Participants earn VAULT tokens proportional to their stake size, lock period, and 
;; tier membership, creating sustainable yield generation in the Bitcoin ecosystem.

;; TOKEN & CONSTANTS DEFINITION

(define-fungible-token VAULT-TOKEN u0)

(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u1000))
(define-constant ERR-INVALID-PROTOCOL (err u1001))
(define-constant ERR-INVALID-AMOUNT (err u1002))
(define-constant ERR-INSUFFICIENT-STX (err u1003))
(define-constant ERR-COOLDOWN-ACTIVE (err u1004))
(define-constant ERR-NO-STAKE (err u1005))
(define-constant ERR-BELOW-MINIMUM (err u1006))
(define-constant ERR-PAUSED (err u1007))

;; PROTOCOL STATE VARIABLES

(define-data-var contract-paused bool false)
(define-data-var emergency-mode bool false)
(define-data-var stx-pool uint u0)

;; Yield Farming Parameters
(define-data-var base-reward-rate uint u500)    ;; 5% base APY (100 = 1%)
(define-data-var bonus-rate uint u100)          ;; 1% bonus multiplier
(define-data-var minimum-stake uint u1000000)   ;; 1 STX minimum stake
(define-data-var cooldown-period uint u1440)    ;; 24-hour unstaking delay
(define-data-var proposal-count uint u0)

;; DATA STORAGE MAPS

;; DAO Governance Proposals
(define-map Proposals
    { proposal-id: uint }
    {
        creator: principal,
        description: (string-utf8 256),
        start-block: uint,
        end-block: uint,
        executed: bool,
        votes-for: uint,
        votes-against: uint,
        minimum-votes: uint
    }
)

;; User Portfolio Tracking
(define-map UserPositions
    principal
    {
        total-collateral: uint,
        total-debt: uint,
        health-factor: uint,
        last-updated: uint,
        stx-staked: uint,
        vault-tokens: uint,
        voting-power: uint,
        tier-level: uint,
        rewards-multiplier: uint
    }
)

;; Active Staking Positions
(define-map StakingPositions
    principal
    {
        amount: uint,
        start-block: uint,
        last-claim: uint,
        lock-period: uint,
        cooldown-start: (optional uint),
        accumulated-rewards: uint
    }
)

;; Tier Configuration System
(define-map TierLevels
    uint
    {
        minimum-stake: uint,
        reward-multiplier: uint,
        features-enabled: (list 10 bool)
    }
)

;; PROTOCOL INITIALIZATION

(define-public (initialize-contract)
    (begin
        (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
        
        ;; Bronze Tier - Entry Level
        (map-set TierLevels u1 
            {
                minimum-stake: u1000000,
                reward-multiplier: u100,
                features-enabled: (list true false false false false false false false false false)
            })
        
        ;; Silver Tier - Premium Benefits
        (map-set TierLevels u2
            {
                minimum-stake: u5000000,
                reward-multiplier: u150,
                features-enabled: (list true true true false false false false false false false)
            })
        
        ;; Gold Tier - Maximum Rewards
        (map-set TierLevels u3
            {
                minimum-stake: u10000000,
                reward-multiplier: u200,
                features-enabled: (list true true true true true false false false false false)
            })
        (ok true)
    )
)

;; CORE STAKING OPERATIONS

(define-public (stake-stx (amount uint) (lock-period uint))
    (let
        (
            (current-position (default-to 
                {
                    total-collateral: u0,
                    total-debt: u0,
                    health-factor: u0,
                    last-updated: u0,
                    stx-staked: u0,
                    vault-tokens: u0,
                    voting-power: u0,
                    tier-level: u0,
                    rewards-multiplier: u100
                }
                (map-get? UserPositions tx-sender)))
        )
        (asserts! (is-valid-lock-period lock-period) ERR-INVALID-PROTOCOL)
        (asserts! (not (var-get contract-paused)) ERR-PAUSED)
        (asserts! (>= amount (var-get minimum-stake)) ERR-BELOW-MINIMUM)
        
        ;; Transfer STX to contract
        (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
        
        (let
            (
                (new-total-stake (+ (get stx-staked current-position) amount))
                (tier-info (get-tier-info new-total-stake))
                (lock-multiplier (calculate-lock-multiplier lock-period))
            )
            
            ;; Create staking position
            (map-set StakingPositions
                tx-sender
                {
                    amount: amount,
                    start-block: stacks-block-height,
                    last-claim: stacks-block-height,
                    lock-period: lock-period,
                    cooldown-start: none,
                    accumulated-rewards: u0
                }
            )
            
            ;; Update user position with tier benefits
            (map-set UserPositions
                tx-sender
                (merge current-position
                    {
                        stx-staked: new-total-stake,
                        tier-level: (get tier-level tier-info),
                        rewards-multiplier: (* (get reward-multiplier tier-info) lock-multiplier)
                    }
                )
            )
            
            (var-set stx-pool (+ (var-get stx-pool) amount))
            (ok true)
        )
    )
)