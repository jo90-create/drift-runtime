;; Drift-Runtime - Autonomous Customs Compliance Blockchain
;; A decentralized platform for international trade compliance and optimization

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-invalid-amount (err u103))
(define-constant err-already-exists (err u104))
(define-constant err-insufficient-stake (err u105))
(define-constant err-invalid-status (err u106))
(define-constant err-compliance-failed (err u107))
(define-constant err-insufficient-credits (err u108))

;; Minimum stake required for validators (in microSTX)
(define-constant min-validator-stake u1000000)

;; Data Variables
(define-data-var shipment-counter uint u0)
(define-data-var validator-counter uint u0)
(define-data-var trade-route-counter uint u0)

;; Data Maps

;; Validator registration and staking
(define-map validators
  principal
  {
    stake: uint,
    credentials: (string-ascii 100),
    active: bool,
    validator-id: uint,
    total-validations: uint,
    reputation-score: uint
  }
)

;; Shipment tracking with compliance data
(define-map shipments
  uint
  {
    shipper: principal,
    origin: (string-ascii 50),
    destination: (string-ascii 50),
    cargo-description: (string-ascii 200),
    declared-value: uint,
    duty-amount: uint,
    compliance-credits: uint,
    status: (string-ascii 20),
    drift-token-id: uint,
    current-validator: (optional principal),
    inspection-score: uint,
    created-at: uint
  }
)

;; Drift tokens for each shipment
(define-map drift-tokens
  uint
  {
    shipment-id: uint,
    accumulated-credits: uint,
    compliance-checkpoints: uint,
    risk-level: uint,
    token-holder: principal
  }
)

;; Trade routes with dynamic optimization data
(define-map trade-routes
  uint
  {
    route-name: (string-ascii 100),
    origin-country: (string-ascii 50),
    destination-country: (string-ascii 50),
    average-duty-rate: uint,
    active: bool,
    total-shipments: uint,
    optimization-score: uint
  }
)

;; Letter of Credit automation
(define-map letters-of-credit
  uint
  {
    shipment-id: uint,
    beneficiary: principal,
    amount: uint,
    issuer: principal,
    released: bool,
    clearance-required: bool
  }
)

;; Compliance audit trail
(define-map audit-trail
  {shipment-id: uint, checkpoint: uint}
  {
    validator: principal,
    timestamp: uint,
    action: (string-ascii 50),
    jurisdiction: (string-ascii 50),
    notes: (string-ascii 200)
  }
)

;; IoT sensor data integration
(define-map sensor-data
  {shipment-id: uint, sensor-id: uint}
  {
    temperature: int,
    humidity: uint,
    location: (string-ascii 100),
    condition-status: (string-ascii 20),
    timestamp: uint
  }
)

;; Read-only functions

;; Get validator information
(define-read-only (get-validator (validator principal))
  (map-get? validators validator)
)

;; Get shipment details
(define-read-only (get-shipment (shipment-id uint))
  (map-get? shipments shipment-id)
)

;; Get drift token details
(define-read-only (get-drift-token (token-id uint))
  (map-get? drift-tokens token-id)
)

;; Get trade route information
(define-read-only (get-trade-route (route-id uint))
  (map-get? trade-routes route-id)
)

;; Get letter of credit status
(define-read-only (get-letter-of-credit (shipment-id uint))
  (map-get? letters-of-credit shipment-id)
)

;; Get audit trail entry
(define-read-only (get-audit-entry (shipment-id uint) (checkpoint uint))
  (map-get? audit-trail {shipment-id: shipment-id, checkpoint: checkpoint})
)

;; Get sensor data
(define-read-only (get-sensor-data (shipment-id uint) (sensor-id uint))
  (map-get? sensor-data {shipment-id: shipment-id, sensor-id: sensor-id})
)

;; Calculate predicted inspection likelihood (simplified AI simulation)
(define-read-only (predict-inspection-likelihood (shipment-id uint))
  (let
    (
      (shipment (unwrap! (get-shipment shipment-id) err-not-found))
      (base-risk (get inspection-score shipment))
      (credits (get compliance-credits shipment))
    )
    (ok (if (>= credits u100)
      (/ base-risk u2)  ;; Higher credits reduce inspection likelihood
      base-risk))
  )
)

;; Public functions

;; Register as a validator
(define-public (register-validator (credentials (string-ascii 100)))
  (let
    (
      (validator-id (+ (var-get validator-counter) u1))
    )
    (asserts! (is-none (get-validator tx-sender)) err-already-exists)
    (try! (stx-transfer? min-validator-stake tx-sender (as-contract tx-sender)))
    (map-set validators tx-sender {
      stake: min-validator-stake,
      credentials: credentials,
      active: true,
      validator-id: validator-id,
      total-validations: u0,
      reputation-score: u100
    })
    (var-set validator-counter validator-id)
    (ok validator-id)
  )
)

;; Increase validator stake
(define-public (increase-validator-stake (amount uint))
  (let
    (
      (validator (unwrap! (get-validator tx-sender) err-not-found))
      (current-stake (get stake validator))
    )
    (asserts! (get active validator) err-unauthorized)
    (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
    (map-set validators tx-sender
      (merge validator {stake: (+ current-stake amount)})
    )
    (ok (+ current-stake amount))
  )
)

;; Create a new shipment
(define-public (create-shipment
  (origin (string-ascii 50))
  (destination (string-ascii 50))
  (cargo-description (string-ascii 200))
  (declared-value uint)
  (predicted-duty uint))
  (let
    (
      (shipment-id (+ (var-get shipment-counter) u1))
      (inspection-score (mod declared-value u100))
    )
    (asserts! (> declared-value u0) err-invalid-amount)
    (map-set shipments shipment-id {
      shipper: tx-sender,
      origin: origin,
      destination: destination,
      cargo-description: cargo-description,
      declared-value: declared-value,
      duty-amount: predicted-duty,
      compliance-credits: u0,
      status: "created",
      drift-token-id: shipment-id,
      current-validator: none,
      inspection-score: inspection-score,
      created-at: block-height
    })
    (map-set drift-tokens shipment-id {
      shipment-id: shipment-id,
      accumulated-credits: u0,
      compliance-checkpoints: u0,
      risk-level: inspection-score,
      token-holder: tx-sender
    })
    (var-set shipment-counter shipment-id)
    (ok shipment-id)
  )
)

;; Validate shipment compliance
(define-public (validate-shipment (shipment-id uint) (compliance-passed bool))
  (let
    (
      (shipment (unwrap! (get-shipment shipment-id) err-not-found))
      (validator (unwrap! (get-validator tx-sender) err-unauthorized))
      (drift-token (unwrap! (get-drift-token shipment-id) err-not-found))
    )
    (asserts! (get active validator) err-unauthorized)
    (asserts! compliance-passed err-compliance-failed)

    ;; Update shipment with validator and new status
    (map-set shipments shipment-id
      (merge shipment {
        current-validator: (some tx-sender),
        status: "validated",
        compliance-credits: (+ (get compliance-credits shipment) u10)
      })
    )

    ;; Update drift token
    (map-set drift-tokens shipment-id
      (merge drift-token {
        accumulated-credits: (+ (get accumulated-credits drift-token) u10),
        compliance-checkpoints: (+ (get compliance-checkpoints drift-token) u1),
        risk-level: (if (> (get risk-level drift-token) u10)
          (- (get risk-level drift-token) u10)
          u0)
      })
    )

    ;; Update validator stats
    (map-set validators tx-sender
      (merge validator {
        total-validations: (+ (get total-validations validator) u1),
        reputation-score: (+ (get reputation-score validator) u5)
      })
    )

    (ok true)
  )
)

;; Add audit trail entry
(define-public (add-audit-entry
  (shipment-id uint)
  (checkpoint uint)
  (action (string-ascii 50))
  (jurisdiction (string-ascii 50))
  (notes (string-ascii 200)))
  (let
    (
      (shipment (unwrap! (get-shipment shipment-id) err-not-found))
      (validator (unwrap! (get-validator tx-sender) err-unauthorized))
    )
    (asserts! (get active validator) err-unauthorized)
    (map-set audit-trail {shipment-id: shipment-id, checkpoint: checkpoint} {
      validator: tx-sender,
      timestamp: block-height,
      action: action,
      jurisdiction: jurisdiction,
      notes: notes
    })
    (ok true)
  )
)

;; Record IoT sensor data
(define-public (record-sensor-data
  (shipment-id uint)
  (sensor-id uint)
  (temperature int)
  (humidity uint)
  (location (string-ascii 100))
  (condition-status (string-ascii 20)))
  (let
    (
      (shipment (unwrap! (get-shipment shipment-id) err-not-found))
    )
    (asserts! (is-eq (get shipper shipment) tx-sender) err-unauthorized)
    (map-set sensor-data {shipment-id: shipment-id, sensor-id: sensor-id} {
      temperature: temperature,
      humidity: humidity,
      location: location,
      condition-status: condition-status,
      timestamp: block-height
    })
    (ok true)
  )
)

;; Create trade route
(define-public (create-trade-route
  (route-name (string-ascii 100))
  (origin-country (string-ascii 50))
  (destination-country (string-ascii 50))
  (average-duty-rate uint))
  (let
    (
      (route-id (+ (var-get trade-route-counter) u1))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set trade-routes route-id {
      route-name: route-name,
      origin-country: origin-country,
      destination-country: destination-country,
      average-duty-rate: average-duty-rate,
      active: true,
      total-shipments: u0,
      optimization-score: u50
    })
    (var-set trade-route-counter route-id)
    (ok route-id)
  )
)

;; Update trade route optimization score
(define-public (update-route-optimization (route-id uint) (new-score uint))
  (let
    (
      (route (unwrap! (get-trade-route route-id) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set trade-routes route-id
      (merge route {optimization-score: new-score})
    )
    (ok true)
  )
)

;; Issue letter of credit
(define-public (issue-letter-of-credit
  (shipment-id uint)
  (beneficiary principal)
  (amount uint))
  (let
    (
      (shipment (unwrap! (get-shipment shipment-id) err-not-found))
    )
    (asserts! (is-eq (get shipper shipment) tx-sender) err-unauthorized)
    (asserts! (> amount u0) err-invalid-amount)
    (map-set letters-of-credit shipment-id {
      shipment-id: shipment-id,
      beneficiary: beneficiary,
      amount: amount,
      issuer: tx-sender,
      released: false,
      clearance-required: true
    })
    (ok true)
  )
)

;; Release letter of credit upon customs clearance
(define-public (release-letter-of-credit (shipment-id uint))
  (let
    (
      (lc (unwrap! (get-letter-of-credit shipment-id) err-not-found))
      (shipment (unwrap! (get-shipment shipment-id) err-not-found))
      (validator (unwrap! (get-validator tx-sender) err-unauthorized))
    )
    (asserts! (get active validator) err-unauthorized)
    (asserts! (is-eq (get status shipment) "validated") err-invalid-status)
    (asserts! (not (get released lc)) err-invalid-status)

    ;; Transfer funds from issuer to beneficiary
    (try! (as-contract (stx-transfer? (get amount lc) tx-sender (get beneficiary lc))))

    (map-set letters-of-credit shipment-id
      (merge lc {released: true, clearance-required: false})
    )
    (ok true)
  )
)

;; Update shipment status
(define-public (update-shipment-status (shipment-id uint) (new-status (string-ascii 20)))
  (let
    (
      (shipment (unwrap! (get-shipment shipment-id) err-not-found))
    )
    (asserts! (or
      (is-eq (get shipper shipment) tx-sender)
      (is-some (get-validator tx-sender)))
      err-unauthorized)
    (map-set shipments shipment-id
      (merge shipment {status: new-status})
    )
    (ok true)
  )
)

;; Award compliance credits
(define-public (award-compliance-credits (shipment-id uint) (credits uint))
  (let
    (
      (shipment (unwrap! (get-shipment shipment-id) err-not-found))
      (drift-token (unwrap! (get-drift-token shipment-id) err-not-found))
      (validator (unwrap! (get-validator tx-sender) err-unauthorized))
    )
    (asserts! (get active validator) err-unauthorized)
    (map-set shipments shipment-id
      (merge shipment {
        compliance-credits: (+ (get compliance-credits shipment) credits)
      })
    )
    (map-set drift-tokens shipment-id
      (merge drift-token {
        accumulated-credits: (+ (get accumulated-credits drift-token) credits)
      })
    )
    (ok true)
  )
)

;; Deactivate validator
(define-public (deactivate-validator (validator-principal principal))
  (let
    (
      (validator (unwrap! (get-validator validator-principal) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set validators validator-principal
      (merge validator {active: false})
    )
    (ok true)
  )
)
