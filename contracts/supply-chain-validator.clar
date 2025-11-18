;; title: supply-chain-validator
;; version: 1.0.0
;; summary: Validates each stage of movement from farm to distributor to retailer
;; description: Tracks custody transfers and validates supply chain transitions with authorization

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-not-found (err u201))
(define-constant err-already-exists (err u202))
(define-constant err-unauthorized (err u203))
(define-constant err-invalid-stage (err u204))
(define-constant err-invalid-transition (err u205))
(define-constant err-invalid-input (err u206))

;; Supply Chain Stage Constants
(define-constant stage-farm u1)
(define-constant stage-processing u2)
(define-constant stage-distributor u3)
(define-constant stage-retailer u4)
(define-constant stage-consumer u5)

;; Entity Type Constants
(define-constant entity-type-farmer u1)
(define-constant entity-type-processor u2)
(define-constant entity-type-distributor u3)
(define-constant entity-type-retailer u4)

;; Data Variables
(define-data-var movement-counter uint u0)

;; Data Maps

;; Registered entities (participants in supply chain)
(define-map entities
  { entity-address: principal }
  {
    entity-name: (string-ascii 100),
    entity-type: uint,
    location: (string-ascii 100),
    certification: (string-ascii 50),
    is-active: bool,
    registered-at: uint
  }
)

;; Track product movements through supply chain
(define-map movements
  { movement-id: uint }
  {
    batch-id: uint,
    from-entity: principal,
    to-entity: principal,
    from-stage: uint,
    to-stage: uint,
    quantity: uint,
    location: (string-ascii 100),
    timestamp: uint,
    verified: bool,
    notes: (string-ascii 200)
  }
)

;; Track current custody of batches
(define-map batch-custody
  { batch-id: uint }
  {
    current-holder: principal,
    current-stage: uint,
    last-movement-id: uint,
    updated-at: uint
  }
)

;; Track movement history for each batch
(define-map batch-movement-history
  { batch-id: uint, index: uint }
  { movement-id: uint }
)

(define-map batch-movement-counter
  { batch-id: uint }
  { counter: uint }
)

;; Private Functions

(define-private (is-valid-stage (stage uint))
  (and 
    (>= stage stage-farm)
    (<= stage stage-consumer)
  )
)

(define-private (is-valid-entity-type (entity-type uint))
  (and 
    (>= entity-type entity-type-farmer)
    (<= entity-type entity-type-retailer)
  )
)

(define-private (is-valid-transition (from-stage uint) (to-stage uint))
  (and 
    (is-valid-stage from-stage)
    (is-valid-stage to-stage)
    (is-eq to-stage (+ from-stage u1))
  )
)

(define-private (is-entity-registered (entity principal))
  (match (map-get? entities { entity-address: entity })
    entity-data (get is-active entity-data)
    false
  )
)

(define-private (is-current-holder (batch-id uint) (holder principal))
  (match (map-get? batch-custody { batch-id: batch-id })
    custody-data (is-eq (get current-holder custody-data) holder)
    false
  )
)

;; Public Functions

;; Register a new entity in the supply chain
(define-public (register-entity
  (entity-name (string-ascii 100))
  (entity-type uint)
  (location (string-ascii 100))
  (certification (string-ascii 50))
  )
  (begin
    ;; Validate inputs
    (asserts! (> (len entity-name) u0) err-invalid-input)
    (asserts! (is-valid-entity-type entity-type) err-invalid-input)
    (asserts! (> (len location) u0) err-invalid-input)
    
    ;; Check if already registered
    (asserts! (is-none (map-get? entities { entity-address: tx-sender })) err-already-exists)
    
    ;; Register entity
    (map-set entities
      { entity-address: tx-sender }
      {
        entity-name: entity-name,
        entity-type: entity-type,
        location: location,
        certification: certification,
        is-active: true,
        registered-at: stacks-block-height
      }
    )
    
    (ok true)
  )
)

;; Initialize batch in supply chain (called by farmer)
(define-public (initialize-batch-custody (batch-id uint))
  (begin
    ;; Verify sender is registered
    (asserts! (is-entity-registered tx-sender) err-unauthorized)
    
    ;; Check batch doesn't already exist in custody tracking
    (asserts! (is-none (map-get? batch-custody { batch-id: batch-id })) err-already-exists)
    
    ;; Initialize custody record
    (map-set batch-custody
      { batch-id: batch-id }
      {
        current-holder: tx-sender,
        current-stage: stage-farm,
        last-movement-id: u0,
        updated-at: stacks-block-height
      }
    )
    
    ;; Initialize movement counter
    (map-set batch-movement-counter
      { batch-id: batch-id }
      { counter: u0 }
    )
    
    (ok true)
  )
)

;; Record movement to next stage in supply chain
(define-public (record-movement
  (batch-id uint)
  (to-entity principal)
  (to-stage uint)
  (quantity uint)
  (location (string-ascii 100))
  (notes (string-ascii 200))
  )
  (let
    (
      (custody-data (unwrap! (map-get? batch-custody { batch-id: batch-id }) err-not-found))
      (current-stage (get current-stage custody-data))
      (current-holder (get current-holder custody-data))
      (new-movement-id (+ (var-get movement-counter) u1))
      (movement-count (default-to u0 (get counter (map-get? batch-movement-counter { batch-id: batch-id }))))
    )
    ;; Verify sender is current holder
    (asserts! (is-current-holder batch-id tx-sender) err-unauthorized)
    
    ;; Verify recipient is registered
    (asserts! (is-entity-registered to-entity) err-unauthorized)
    
    ;; Validate transition
    (asserts! (is-valid-transition current-stage to-stage) err-invalid-transition)
    
    ;; Validate inputs
    (asserts! (> quantity u0) err-invalid-input)
    (asserts! (> (len location) u0) err-invalid-input)
    
    ;; Create movement record
    (map-set movements
      { movement-id: new-movement-id }
      {
        batch-id: batch-id,
        from-entity: current-holder,
        to-entity: to-entity,
        from-stage: current-stage,
        to-stage: to-stage,
        quantity: quantity,
        location: location,
        timestamp: stacks-block-height,
        verified: false,
        notes: notes
      }
    )
    
    ;; Update custody
    (map-set batch-custody
      { batch-id: batch-id }
      {
        current-holder: to-entity,
        current-stage: to-stage,
        last-movement-id: new-movement-id,
        updated-at: stacks-block-height
      }
    )
    
    ;; Track in movement history
    (map-set batch-movement-history
      { batch-id: batch-id, index: movement-count }
      { movement-id: new-movement-id }
    )
    
    (map-set batch-movement-counter
      { batch-id: batch-id }
      { counter: (+ movement-count u1) }
    )
    
    ;; Increment global counter
    (var-set movement-counter new-movement-id)
    
    (ok new-movement-id)
  )
)

;; Verify a movement (called by receiving entity)
(define-public (verify-movement (movement-id uint))
  (let
    (
      (movement-data (unwrap! (map-get? movements { movement-id: movement-id }) err-not-found))
    )
    ;; Verify caller is the recipient
    (asserts! (is-eq tx-sender (get to-entity movement-data)) err-unauthorized)
    
    ;; Update verification status
    (map-set movements
      { movement-id: movement-id }
      (merge movement-data { verified: true })
    )
    
    (ok true)
  )
)

;; Deactivate an entity
(define-public (deactivate-entity)
  (let
    (
      (entity-data (unwrap! (map-get? entities { entity-address: tx-sender }) err-not-found))
    )
    (map-set entities
      { entity-address: tx-sender }
      (merge entity-data { is-active: false })
    )
    
    (ok true)
  )
)

;; Read-Only Functions

;; Get entity information
(define-read-only (get-entity (entity-address principal))
  (ok (map-get? entities { entity-address: entity-address }))
)

;; Get movement information
(define-read-only (get-movement (movement-id uint))
  (ok (map-get? movements { movement-id: movement-id }))
)

;; Get current batch custody
(define-read-only (get-batch-custody (batch-id uint))
  (ok (map-get? batch-custody { batch-id: batch-id }))
)

;; Get batch movement by index
(define-read-only (get-batch-movement (batch-id uint) (index uint))
  (ok (map-get? batch-movement-history { batch-id: batch-id, index: index }))
)

;; Get total movements for a batch
(define-read-only (get-batch-movement-count (batch-id uint))
  (ok (default-to u0 (get counter (map-get? batch-movement-counter { batch-id: batch-id }))))
)

;; Get total movements recorded
(define-read-only (get-total-movements)
  (ok (var-get movement-counter))
)

;; Check if entity is registered and active
(define-read-only (check-entity-registered (entity principal))
  (ok (is-entity-registered entity))
)

;; Check if caller is current holder of batch
(define-read-only (check-current-holder (batch-id uint) (holder principal))
  (ok (is-current-holder batch-id holder))
)

