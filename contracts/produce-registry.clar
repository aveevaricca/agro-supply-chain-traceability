;; title: produce-registry
;; version: 1.0.0
;; summary: Manages registration and tracking of crop batches throughout their lifecycle
;; description: Stores crop batch information, origin, and farming processes with complete traceability

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-status (err u104))
(define-constant err-invalid-input (err u105))

;; Batch Status Constants
(define-constant status-registered u1)
(define-constant status-growing u2)
(define-constant status-harvested u3)
(define-constant status-processed u4)
(define-constant status-ready-for-transport u5)

;; Data Variables
(define-data-var batch-counter uint u0)

;; Data Maps
(define-map batches
  { batch-id: uint }
  {
    farmer: principal,
    crop-type: (string-ascii 50),
    planting-date: uint,
    harvest-date: (optional uint),
    quantity: uint,
    location: (string-ascii 100),
    certification: (string-ascii 50),
    status: uint,
    created-at: uint,
    updated-at: uint
  }
)

(define-map batch-processes
  { batch-id: uint, process-id: uint }
  {
    process-type: (string-ascii 50),
    description: (string-ascii 200),
    timestamp: uint,
    performed-by: principal
  }
)

(define-map batch-process-counter
  { batch-id: uint }
  { counter: uint }
)

(define-map farmer-batches
  { farmer: principal, index: uint }
  { batch-id: uint }
)

(define-map farmer-batch-counter
  { farmer: principal }
  { counter: uint }
)

;; Private Functions
(define-private (is-batch-owner (batch-id uint) (caller principal))
  (match (map-get? batches { batch-id: batch-id })
    batch-data (is-eq (get farmer batch-data) caller)
    false
  )
)

(define-private (is-valid-status (status uint))
  (and 
    (>= status status-registered)
    (<= status status-ready-for-transport)
  )
)

;; Public Functions

;; Register a new crop batch
(define-public (register-batch 
  (crop-type (string-ascii 50))
  (planting-date uint)
  (quantity uint)
  (location (string-ascii 100))
  (certification (string-ascii 50))
  )
  (let
    (
      (new-batch-id (+ (var-get batch-counter) u1))
      (farmer-count (default-to u0 (get counter (map-get? farmer-batch-counter { farmer: tx-sender }))))
    )
    ;; Validate inputs
    (asserts! (> (len crop-type) u0) err-invalid-input)
    (asserts! (> quantity u0) err-invalid-input)
    (asserts! (> (len location) u0) err-invalid-input)
    
    ;; Create batch record
    (map-set batches
      { batch-id: new-batch-id }
      {
        farmer: tx-sender,
        crop-type: crop-type,
        planting-date: planting-date,
        harvest-date: none,
        quantity: quantity,
        location: location,
        certification: certification,
        status: status-registered,
        created-at: stacks-block-height,
        updated-at: stacks-block-height
      }
    )
    
    ;; Initialize process counter for this batch
    (map-set batch-process-counter
      { batch-id: new-batch-id }
      { counter: u0 }
    )
    
    ;; Track farmer's batches
    (map-set farmer-batches
      { farmer: tx-sender, index: farmer-count }
      { batch-id: new-batch-id }
    )
    
    (map-set farmer-batch-counter
      { farmer: tx-sender }
      { counter: (+ farmer-count u1) }
    )
    
    ;; Increment global counter
    (var-set batch-counter new-batch-id)
    
    (ok new-batch-id)
  )
)

;; Update batch status
(define-public (update-batch-status (batch-id uint) (new-status uint))
  (let
    (
      (batch-data (unwrap! (map-get? batches { batch-id: batch-id }) err-not-found))
    )
    ;; Verify ownership
    (asserts! (is-batch-owner batch-id tx-sender) err-unauthorized)
    
    ;; Validate status
    (asserts! (is-valid-status new-status) err-invalid-status)
    
    ;; Update batch
    (map-set batches
      { batch-id: batch-id }
      (merge batch-data { 
        status: new-status,
        updated-at: stacks-block-height
      })
    )
    
    (ok true)
  )
)

;; Record harvest information
(define-public (record-harvest (batch-id uint) (harvest-date uint) (final-quantity uint))
  (let
    (
      (batch-data (unwrap! (map-get? batches { batch-id: batch-id }) err-not-found))
    )
    ;; Verify ownership
    (asserts! (is-batch-owner batch-id tx-sender) err-unauthorized)
    
    ;; Validate quantity
    (asserts! (> final-quantity u0) err-invalid-input)
    
    ;; Update batch with harvest info
    (map-set batches
      { batch-id: batch-id }
      (merge batch-data { 
        harvest-date: (some harvest-date),
        quantity: final-quantity,
        status: status-harvested,
        updated-at: stacks-block-height
      })
    )
    
    (ok true)
  )
)

;; Add farming process record
(define-public (add-process 
  (batch-id uint)
  (process-type (string-ascii 50))
  (description (string-ascii 200))
  )
  (let
    (
      (batch-data (unwrap! (map-get? batches { batch-id: batch-id }) err-not-found))
      (process-count (default-to u0 (get counter (map-get? batch-process-counter { batch-id: batch-id }))))
      (new-process-id (+ process-count u1))
    )
    ;; Verify ownership
    (asserts! (is-batch-owner batch-id tx-sender) err-unauthorized)
    
    ;; Validate inputs
    (asserts! (> (len process-type) u0) err-invalid-input)
    (asserts! (> (len description) u0) err-invalid-input)
    
    ;; Add process record
    (map-set batch-processes
      { batch-id: batch-id, process-id: new-process-id }
      {
        process-type: process-type,
        description: description,
        timestamp: stacks-block-height,
        performed-by: tx-sender
      }
    )
    
    ;; Update process counter
    (map-set batch-process-counter
      { batch-id: batch-id }
      { counter: new-process-id }
    )
    
    (ok new-process-id)
  )
)

;; Read-Only Functions

;; Get batch information
(define-read-only (get-batch (batch-id uint))
  (ok (map-get? batches { batch-id: batch-id }))
)

;; Get process information
(define-read-only (get-process (batch-id uint) (process-id uint))
  (ok (map-get? batch-processes { batch-id: batch-id, process-id: process-id }))
)

;; Get total number of batches
(define-read-only (get-total-batches)
  (ok (var-get batch-counter))
)

;; Get farmer's batch by index
(define-read-only (get-farmer-batch (farmer principal) (index uint))
  (ok (map-get? farmer-batches { farmer: farmer, index: index }))
)

;; Get farmer's total batch count
(define-read-only (get-farmer-batch-count (farmer principal))
  (ok (default-to u0 (get counter (map-get? farmer-batch-counter { farmer: farmer }))))
)

;; Get batch process count
(define-read-only (get-batch-process-count (batch-id uint))
  (ok (default-to u0 (get counter (map-get? batch-process-counter { batch-id: batch-id }))))
)

;; Check if caller is batch owner
(define-read-only (check-batch-owner (batch-id uint) (caller principal))
  (ok (is-batch-owner batch-id caller))
)

