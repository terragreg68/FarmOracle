;; Farm Input Price Oracle Smart Contract
;; Provides real-time price feeds for agricultural input markets

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-UNAUTHORIZED (err u100))
(define-constant ERR-NOT-FOUND (err u101))
(define-constant ERR-INVALID-PRICE (err u102))
(define-constant ERR-ORACLE-EXISTS (err u103))
(define-constant ERR-ASSET-EXISTS (err u104))
(define-constant ERR-INSUFFICIENT-ORACLES (err u105))
(define-constant ERR-PRICE-TOO-OLD (err u106))
(define-constant ERR-DEVIATION-TOO-HIGH (err u107))

;; Maximum allowed price deviation (20%)
(define-constant MAX-PRICE-DEVIATION u20)
;; Maximum price age (24 hours in seconds)
(define-constant MAX-PRICE-AGE u86400)
;; Minimum confidence level
(define-constant MIN-CONFIDENCE u50)

;; Data Variables
(define-data-var contract-admin principal CONTRACT-OWNER)
(define-data-var oracle-count uint u0)
(define-data-var asset-count uint u0)

;; Data Maps

;; Oracle registry with reputation and status
(define-map oracles
  principal
  {
    name: (string-ascii 50),
    is-active: bool,
    reputation-score: uint,
    total-submissions: uint,
    successful-submissions: uint,
    registered-at: uint
  }
)

;; Asset configurations
(define-map assets
  (string-ascii 32) ;; asset-id
  {
    name: (string-ascii 50),
    category: (string-ascii 20),
    unit: (string-ascii 10),
    min-oracles: uint,
    deviation-threshold: uint,
    is-active: bool,
    created-at: uint
  }
)

;; Current price feeds (latest aggregated prices)
(define-map price-feeds
  (string-ascii 32) ;; asset-id
  {
    price: uint,
    timestamp: uint,
    confidence: uint,
    oracle-count: uint,
    last-updated: uint
  }
)

;; Individual price submissions from oracles
(define-map price-submissions
  { asset-id: (string-ascii 32), oracle: principal, submission-id: uint }
  {
    price: uint,
    timestamp: uint,
    confidence: uint,
    block-height: uint
  }
)

;; Price history for analytics
(define-map price-history
  { asset-id: (string-ascii 32), timestamp: uint }
  {
    price: uint,
    volume: uint,
    high: uint,
    low: uint,
    oracle-count: uint
  }
)

;; Oracle authorization by admin
(define-map oracle-permissions
  { oracle: principal, asset-id: (string-ascii 32) }
  bool
)

;; Submission counter for unique IDs
(define-data-var submission-counter uint u0)

;; Admin Functions

;; Register a new price oracle
(define-public (register-oracle (oracle principal) (name (string-ascii 50)))
  (begin
    (asserts! (is-eq tx-sender (var-get contract-admin)) ERR-UNAUTHORIZED)
    (asserts! (is-none (map-get? oracles oracle)) ERR-ORACLE-EXISTS)
    
    (map-set oracles oracle {
      name: name,
      is-active: true,
      reputation-score: u100,
      total-submissions: u0,
      successful-submissions: u0,
      registered-at: stacks-block-height
    })
    
    (var-set oracle-count (+ (var-get oracle-count) u1))
    (ok oracle)
  )
)

;; Add a new asset for price tracking
(define-public (add-asset 
    (asset-id (string-ascii 32))
    (name (string-ascii 50))
    (category (string-ascii 20))
    (unit (string-ascii 10))
    (min-oracles uint)
    (deviation-threshold uint)
  )
  (begin
    (asserts! (is-eq tx-sender (var-get contract-admin)) ERR-UNAUTHORIZED)
    (asserts! (is-none (map-get? assets asset-id)) ERR-ASSET-EXISTS)
    
    (map-set assets asset-id {
      name: name,
      category: category,
      unit: unit,
      min-oracles: min-oracles,
      deviation-threshold: deviation-threshold,
      is-active: true,
      created-at: stacks-block-height
    })
    
    (var-set asset-count (+ (var-get asset-count) u1))
    (ok asset-id)
  )
)

;; Authorize oracle for specific asset
(define-public (authorize-oracle (oracle principal) (asset-id (string-ascii 32)))
  (begin
    (asserts! (is-eq tx-sender (var-get contract-admin)) ERR-UNAUTHORIZED)
    (asserts! (is-some (map-get? oracles oracle)) ERR-NOT-FOUND)
    (asserts! (is-some (map-get? assets asset-id)) ERR-NOT-FOUND)
    
    (map-set oracle-permissions { oracle: oracle, asset-id: asset-id } true)
    (ok true)
  )
)

;; Oracle Functions

;; Submit price data for an asset
(define-public (submit-price 
    (asset-id (string-ascii 32))
    (price uint)
    (confidence uint)
  )
  (let (
    (oracle-info (unwrap! (map-get? oracles tx-sender) ERR-UNAUTHORIZED))
    (asset-info (unwrap! (map-get? assets asset-id) ERR-NOT-FOUND))
    (submission-id (var-get submission-counter))
  )
    ;; Validate oracle is authorized
    (asserts! (get is-active oracle-info) ERR-UNAUTHORIZED)
    (asserts! 
      (default-to false 
        (map-get? oracle-permissions { oracle: tx-sender, asset-id: asset-id })
      ) 
      ERR-UNAUTHORIZED
    )
    
    ;; Validate price and confidence
    (asserts! (> price u0) ERR-INVALID-PRICE)
    (asserts! (>= confidence MIN-CONFIDENCE) ERR-INVALID-PRICE)
    (asserts! (<= confidence u100) ERR-INVALID-PRICE)
    
    ;; Store price submission
    (map-set price-submissions 
      { asset-id: asset-id, oracle: tx-sender, submission-id: submission-id }
      {
        price: price,
        timestamp: stacks-block-height,
        confidence: confidence,
        block-height: stacks-block-height
      }
    )
    
    ;; Update oracle stats
    (map-set oracles tx-sender (merge oracle-info {
      total-submissions: (+ (get total-submissions oracle-info) u1)
    }))
    
    ;; Increment submission counter
    (var-set submission-counter (+ submission-id u1))
    
    ;; Try to aggregate prices
    (try! (aggregate-prices asset-id))
    
    (ok submission-id)
  )
)

;; Internal function to aggregate prices from multiple oracles
(define-private (aggregate-prices (asset-id (string-ascii 32)))
  (let (
    (asset-info (unwrap! (map-get? assets asset-id) ERR-NOT-FOUND))
    (current-feed (map-get? price-feeds asset-id))
  )
    ;; For now, simple implementation - would need more complex aggregation
    ;; This is a simplified version for demonstration
    (ok true)
  )
)

;; Public Query Functions

;; Get latest price for an asset
(define-read-only (get-asset-price (asset-id (string-ascii 32)))
  (map-get? price-feeds asset-id)
)

;; Get asset configuration
(define-read-only (get-asset-info (asset-id (string-ascii 32)))
  (map-get? assets asset-id)
)

;; Get oracle information
(define-read-only (get-oracle-info (oracle principal))
  (map-get? oracles oracle)
)

;; Check if oracle is authorized for asset
(define-read-only (is-oracle-authorized (oracle principal) (asset-id (string-ascii 32)))
  (default-to false 
    (map-get? oracle-permissions { oracle: oracle, asset-id: asset-id })
  )
)

;; Get price history
(define-read-only (get-price-history (asset-id (string-ascii 32)) (timestamp uint))
  (map-get? price-history { asset-id: asset-id, timestamp: timestamp })
)

;; Get oracle count
(define-read-only (get-oracle-count)
  (var-get oracle-count)
)

;; Get asset count
(define-read-only (get-asset-count)
  (var-get asset-count)
)

;; Get contract admin
(define-read-only (get-contract-admin)
  (var-get contract-admin)
)

;; Price validation functions

;; Validate price is within acceptable deviation
(define-private (is-price-valid (new-price uint) (reference-price uint) (threshold uint))
  (let (
    (price-diff (if (> new-price reference-price)
                   (- new-price reference-price)
                   (- reference-price new-price)))
    (deviation-pct (/ (* price-diff u100) reference-price))
  )
    (<= deviation-pct threshold)
  )
)

;; Advanced query functions

;; Get multiple asset prices
(define-read-only (get-multiple-prices (asset-ids (list 10 (string-ascii 32))))
  (map get-asset-price asset-ids)
)

;; Calculate price statistics
(define-read-only (calculate-price-stats (asset-id (string-ascii 32)))
  (let (
    (current-price (map-get? price-feeds asset-id))
  )
    (match current-price
      price-data (some {
        asset-id: asset-id,
        current-price: (get price price-data),
        confidence: (get confidence price-data),
        age: (- stacks-block-height (get timestamp price-data)),
        oracle-count: (get oracle-count price-data)
      })
      none
    )
  )
)

;; Emergency functions

;; Deactivate oracle (emergency)
(define-public (deactivate-oracle (oracle principal))
  (let (
    (oracle-info (unwrap! (map-get? oracles oracle) ERR-NOT-FOUND))
  )
    (asserts! (is-eq tx-sender (var-get contract-admin)) ERR-UNAUTHORIZED)
    
    (map-set oracles oracle (merge oracle-info {
      is-active: false
    }))
    
    (ok true)
  )
)

;; Update asset status
(define-public (update-asset-status (asset-id (string-ascii 32)) (is-active bool))
  (let (
    (asset-info (unwrap! (map-get? assets asset-id) ERR-NOT-FOUND))
  )
    (asserts! (is-eq tx-sender (var-get contract-admin)) ERR-UNAUTHORIZED)
    
    (map-set assets asset-id (merge asset-info {
      is-active: is-active
    }))
    
    (ok true)
  )
)

;; Transfer admin rights
(define-public (transfer-admin (new-admin principal))
  (begin
    (asserts! (is-eq tx-sender (var-get contract-admin)) ERR-UNAUTHORIZED)
    (var-set contract-admin new-admin)
    (ok new-admin)
  )
)

;; title: farm-oracle
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;

