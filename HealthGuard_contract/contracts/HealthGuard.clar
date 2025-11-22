;; title: HealthGuard
;; version: 1.0.0
;; summary: Healthcare resilience pool tokenizing pandemic preparedness infrastructure
;; description: A decentralized platform for managing pandemic preparedness resources,
;;              biodefense capabilities, and medical supply chain robustness through
;;              tokenization and transparent governance.

;; traits
;;

;; token definitions
;; Fungible token for pool shares
(define-fungible-token health-guard-token)

;; constants
;;
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-authorized (err u101))
(define-constant err-invalid-amount (err u102))
(define-constant err-insufficient-balance (err u103))
(define-constant err-asset-not-found (err u104))
(define-constant err-already-exists (err u105))
(define-constant err-invalid-status (err u106))
(define-constant err-invalid-priority (err u107))
(define-constant err-supply-chain-not-found (err u108))

;; Asset categories
(define-constant CATEGORY-VACCINES u1)
(define-constant CATEGORY-PPE u2)
(define-constant CATEGORY-VENTILATORS u3)
(define-constant CATEGORY-DIAGNOSTICS u4)
(define-constant CATEGORY-MEDICATIONS u5)
(define-constant CATEGORY-BIODEFENSE u6)

;; Priority levels
(define-constant PRIORITY-CRITICAL u1)
(define-constant PRIORITY-HIGH u2)
(define-constant PRIORITY-MEDIUM u3)
(define-constant PRIORITY-LOW u4)

;; data vars
;;
(define-data-var total-pool-value uint u0)
(define-data-var asset-counter uint u0)
(define-data-var supply-chain-counter uint u0)
(define-data-var emergency-mode-active bool false)
(define-data-var minimum-stake-amount uint u1000000) ;; 1 STX in micro-STX

;; data maps
;;

;; Pool participants and their stakes
(define-map pool-participants
    principal
    {
        stake-amount: uint,
        token-balance: uint,
        join-block: uint,
        reputation-score: uint
    }
)

;; Healthcare infrastructure assets
(define-map healthcare-assets
    uint ;; asset-id
    {
        asset-name: (string-ascii 100),
        category: uint,
        priority: uint,
        quantity: uint,
        value-per-unit: uint,
        location: (string-ascii 200),
        status: (string-ascii 20),
        owner: principal,
        created-at: uint,
        last-updated: uint
    }
)

;; Biodefense capabilities registry
(define-map biodefense-capabilities
    uint ;; capability-id
    {
        capability-name: (string-ascii 100),
        description: (string-utf8 500),
        readiness-level: uint,
        capacity: uint,
        operational-cost: uint,
        manager: principal,
        activated: bool
    }
)

;; Medical supply chain tracking
(define-map supply-chain-entries
    uint ;; entry-id
    {
        asset-id: uint,
        origin: (string-ascii 100),
        destination: (string-ascii 100),
        current-location: (string-ascii 100),
        quantity: uint,
        shipment-status: (string-ascii 20),
        shipped-at: uint,
        expected-delivery: uint,
        verified: bool
    }
)

;; Emergency response authorizations
(define-map emergency-responders
    principal
    {
        authorized: bool,
        role: (string-ascii 50),
        authorization-level: uint
    }
)

;; Pandemic preparedness metrics
(define-map preparedness-metrics
    uint ;; timestamp (block-height)
    {
        total-assets: uint,
        total-capacity: uint,
        readiness-score: uint,
        supply-chain-efficiency: uint
    }
)

;; public functions
;;

;; Join the resilience pool by staking tokens
(define-public (join-pool (stake-amount uint))
    (let
        (
            (participant tx-sender)
        )
        (asserts! (>= stake-amount (var-get minimum-stake-amount)) err-invalid-amount)
        (asserts! (is-none (map-get? pool-participants participant)) err-already-exists)

        ;; Transfer STX stake to contract
        (try! (stx-transfer? stake-amount tx-sender (as-contract tx-sender)))

        ;; Mint health-guard tokens (1:1 ratio)
        (try! (ft-mint? health-guard-token stake-amount participant))

        ;; Register participant
        (map-set pool-participants participant {
            stake-amount: stake-amount,
            token-balance: stake-amount,
            join-block: stacks-block-height,
            reputation-score: u100
        })

        ;; Update total pool value
        (var-set total-pool-value (+ (var-get total-pool-value) stake-amount))

        (ok true)
    )
)

;; Add stake to existing position
(define-public (add-stake (additional-amount uint))
    (let
        (
            (participant tx-sender)
            (current-participant (unwrap! (map-get? pool-participants participant) err-not-authorized))
        )
        (asserts! (> additional-amount u0) err-invalid-amount)

        ;; Transfer additional STX stake
        (try! (stx-transfer? additional-amount tx-sender (as-contract tx-sender)))

        ;; Mint additional tokens
        (try! (ft-mint? health-guard-token additional-amount participant))

        ;; Update participant record
        (map-set pool-participants participant (merge current-participant {
            stake-amount: (+ (get stake-amount current-participant) additional-amount),
            token-balance: (+ (get token-balance current-participant) additional-amount)
        }))

        ;; Update total pool value
        (var-set total-pool-value (+ (var-get total-pool-value) additional-amount))

        (ok true)
    )
)

;; Register a new healthcare asset
(define-public (register-healthcare-asset
    (asset-name (string-ascii 100))
    (category uint)
    (priority uint)
    (quantity uint)
    (value-per-unit uint)
    (location (string-ascii 200)))
    (let
        (
            (new-asset-id (+ (var-get asset-counter) u1))
        )
        ;; Validate inputs
        (asserts! (and (>= category CATEGORY-VACCINES) (<= category CATEGORY-BIODEFENSE)) err-invalid-status)
        (asserts! (and (>= priority PRIORITY-CRITICAL) (<= priority PRIORITY-LOW)) err-invalid-priority)
        (asserts! (> quantity u0) err-invalid-amount)

        ;; Register asset
        (map-set healthcare-assets new-asset-id {
            asset-name: asset-name,
            category: category,
            priority: priority,
            quantity: quantity,
            value-per-unit: value-per-unit,
            location: location,
            status: "active",
            owner: tx-sender,
            created-at: stacks-block-height,
            last-updated: stacks-block-height
        })

        ;; Increment counter
        (var-set asset-counter new-asset-id)

        (ok new-asset-id)
    )
)

;; Update asset quantity (for inventory management)
(define-public (update-asset-quantity (asset-id uint) (new-quantity uint))
    (let
        (
            (asset (unwrap! (map-get? healthcare-assets asset-id) err-asset-not-found))
        )
        ;; Verify ownership or emergency responder status
        (asserts!
            (or
                (is-eq (get owner asset) tx-sender)
                (is-authorized-responder tx-sender)
            )
            err-not-authorized
        )

        ;; Update asset
        (map-set healthcare-assets asset-id (merge asset {
            quantity: new-quantity,
            last-updated: stacks-block-height
        }))

        (ok true)
    )
)

;; Register biodefense capability
(define-public (register-biodefense-capability
    (capability-name (string-ascii 100))
    (description (string-utf8 500))
    (readiness-level uint)
    (capacity uint)
    (operational-cost uint))
    (let
        (
            (capability-id (+ (var-get asset-counter) u1))
        )
        (asserts! (and (>= readiness-level u1) (<= readiness-level u5)) err-invalid-status)

        (map-set biodefense-capabilities capability-id {
            capability-name: capability-name,
            description: description,
            readiness-level: readiness-level,
            capacity: capacity,
            operational-cost: operational-cost,
            manager: tx-sender,
            activated: false
        })

        (ok capability-id)
    )
)

;; Activate biodefense capability (emergency response)
(define-public (activate-biodefense (capability-id uint))
    (let
        (
            (capability (unwrap! (map-get? biodefense-capabilities capability-id) err-asset-not-found))
        )
        (asserts! (is-authorized-responder tx-sender) err-not-authorized)

        (map-set biodefense-capabilities capability-id (merge capability {
            activated: true
        }))

        (ok true)
    )
)

;; Create supply chain entry
(define-public (create-supply-chain-entry
    (asset-id uint)
    (origin (string-ascii 100))
    (destination (string-ascii 100))
    (quantity uint)
    (expected-delivery uint))
    (let
        (
            (entry-id (+ (var-get supply-chain-counter) u1))
            (asset (unwrap! (map-get? healthcare-assets asset-id) err-asset-not-found))
        )
        ;; Verify asset ownership
        (asserts! (is-eq (get owner asset) tx-sender) err-not-authorized)
        (asserts! (>= (get quantity asset) quantity) err-insufficient-balance)

        ;; Create supply chain entry
        (map-set supply-chain-entries entry-id {
            asset-id: asset-id,
            origin: origin,
            destination: destination,
            current-location: origin,
            quantity: quantity,
            shipment-status: "in-transit",
            shipped-at: stacks-block-height,
            expected-delivery: expected-delivery,
            verified: false
        })

        ;; Update asset quantity
        (map-set healthcare-assets asset-id (merge asset {
            quantity: (- (get quantity asset) quantity),
            last-updated: stacks-block-height
        }))

        ;; Increment counter
        (var-set supply-chain-counter entry-id)

        (ok entry-id)
    )
)

;; Update supply chain location
(define-public (update-supply-chain-location
    (entry-id uint)
    (new-location (string-ascii 100)))
    (let
        (
            (entry (unwrap! (map-get? supply-chain-entries entry-id) err-supply-chain-not-found))
        )
        (asserts! (is-authorized-responder tx-sender) err-not-authorized)

        (map-set supply-chain-entries entry-id (merge entry {
            current-location: new-location
        }))

        (ok true)
    )
)

;; Verify supply chain delivery
(define-public (verify-delivery (entry-id uint))
    (let
        (
            (entry (unwrap! (map-get? supply-chain-entries entry-id) err-supply-chain-not-found))
            (asset (unwrap! (map-get? healthcare-assets (get asset-id entry)) err-asset-not-found))
        )
        (asserts! (is-authorized-responder tx-sender) err-not-authorized)

        ;; Update supply chain entry
        (map-set supply-chain-entries entry-id (merge entry {
            shipment-status: "delivered",
            verified: true
        }))

        ;; Update asset quantity at destination
        (map-set healthcare-assets (get asset-id entry) (merge asset {
            quantity: (+ (get quantity asset) (get quantity entry)),
            location: (get destination entry),
            last-updated: stacks-block-height
        }))

        (ok true)
    )
)

;; Authorize emergency responder
(define-public (authorize-responder
    (responder principal)
    (role (string-ascii 50))
    (auth-level uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)

        (map-set emergency-responders responder {
            authorized: true,
            role: role,
            authorization-level: auth-level
        })

        (ok true)
    )
)

;; Revoke emergency responder authorization
(define-public (revoke-responder (responder principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)

        (map-set emergency-responders responder {
            authorized: false,
            role: "revoked",
            authorization-level: u0
        })

        (ok true)
    )
)

;; Toggle emergency mode
(define-public (toggle-emergency-mode)
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (var-set emergency-mode-active (not (var-get emergency-mode-active)))
        (ok (var-get emergency-mode-active))
    )
)

;; Record preparedness metrics
(define-public (record-preparedness-metrics
    (total-assets uint)
    (total-capacity uint)
    (readiness-score uint)
    (supply-chain-efficiency uint))
    (begin
        (asserts! (is-authorized-responder tx-sender) err-not-authorized)

        (map-set preparedness-metrics stacks-block-height {
            total-assets: total-assets,
            total-capacity: total-capacity,
            readiness-score: readiness-score,
            supply-chain-efficiency: supply-chain-efficiency
        })

        (ok true)
    )
)

;; read only functions
;;

;; Get participant information
(define-read-only (get-participant-info (participant principal))
    (map-get? pool-participants participant)
)

;; Get healthcare asset details
(define-read-only (get-healthcare-asset (asset-id uint))
    (map-get? healthcare-assets asset-id)
)

;; Get biodefense capability
(define-read-only (get-biodefense-capability (capability-id uint))
    (map-get? biodefense-capabilities capability-id)
)

;; Get supply chain entry
(define-read-only (get-supply-chain-entry (entry-id uint))
    (map-get? supply-chain-entries entry-id)
)

;; Get preparedness metrics for a specific block
(define-read-only (get-preparedness-metrics (block-height-key uint))
    (map-get? preparedness-metrics block-height-key)
)

;; Get total pool value
(define-read-only (get-total-pool-value)
    (ok (var-get total-pool-value))
)

;; Get emergency mode status
(define-read-only (get-emergency-mode-status)
    (ok (var-get emergency-mode-active))
)

;; Get token balance
(define-read-only (get-token-balance (account principal))
    (ok (ft-get-balance health-guard-token account))
)

;; Get total token supply
(define-read-only (get-total-token-supply)
    (ok (ft-get-supply health-guard-token))
)

;; Get asset counter
(define-read-only (get-asset-counter)
    (ok (var-get asset-counter))
)

;; Get supply chain counter
(define-read-only (get-supply-chain-counter)
    (ok (var-get supply-chain-counter))
)

;; Check if address is authorized responder
(define-read-only (is-responder-authorized (responder principal))
    (match (map-get? emergency-responders responder)
        responder-data (ok (get authorized responder-data))
        (ok false)
    )
)

;; Get contract owner
(define-read-only (get-contract-owner)
    (ok contract-owner)
)

;; private functions
;;

;; Check if caller is an authorized emergency responder
(define-private (is-authorized-responder (caller principal))
    (match (map-get? emergency-responders caller)
        responder-data (get authorized responder-data)
        false
    )
)
