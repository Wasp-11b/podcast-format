;; title: podcast-format
;; version: 1.0.0
;; summary: IP registry smart contract for podcast show format and concept intellectual property
;; description: This contract allows podcast creators to register and manage their show format and concept IP rights on the Stacks blockchain

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-registered (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-input (err u104))

;; data vars
(define-data-var registry-count uint u0)

;; data maps
;; Map to store podcast format registrations
(define-map podcast-formats
  { format-id: uint }
  {
    owner: principal,
    title: (string-ascii 100),
    description: (string-utf8 500),
    category: (string-ascii 50),
    registered-at: uint,
    is-active: bool
  }
)

;; Map to track formats by owner
(define-map owner-formats
  { owner: principal, format-id: uint }
  { exists: bool }
)

;; Map to store format metadata/tags
(define-map format-metadata
  { format-id: uint }
  {
    tags: (string-ascii 200),
    website: (string-ascii 100),
    contact: (string-ascii 100)
  }
)

;; public functions

;; Register a new podcast format
(define-public (register-format
  (title (string-ascii 100))
  (description (string-utf8 500))
  (category (string-ascii 50))
  (tags (string-ascii 200))
  (website (string-ascii 100))
  (contact (string-ascii 100)))
  (let
    (
      (format-id (+ (var-get registry-count) u1))
      (caller tx-sender)
    )
    ;; Validate inputs
    (asserts! (> (len title) u0) err-invalid-input)
    (asserts! (> (len description) u0) err-invalid-input)

    ;; Store format registration
    (map-set podcast-formats
      { format-id: format-id }
      {
        owner: caller,
        title: title,
        description: description,
        category: category,
        registered-at: block-height,
        is-active: true
      }
    )

    ;; Store metadata
    (map-set format-metadata
      { format-id: format-id }
      {
        tags: tags,
        website: website,
        contact: contact
      }
    )

    ;; Track ownership
    (map-set owner-formats
      { owner: caller, format-id: format-id }
      { exists: true }
    )

    ;; Increment counter
    (var-set registry-count format-id)

    (ok format-id)
  )
)

;; Update format details (owner only)
(define-public (update-format
  (format-id uint)
  (title (string-ascii 100))
  (description (string-utf8 500))
  (category (string-ascii 50)))
  (let
    (
      (format (unwrap! (map-get? podcast-formats { format-id: format-id }) err-not-found))
      (caller tx-sender)
    )
    ;; Check ownership
    (asserts! (is-eq caller (get owner format)) err-unauthorized)

    ;; Validate inputs
    (asserts! (> (len title) u0) err-invalid-input)
    (asserts! (> (len description) u0) err-invalid-input)

    ;; Update format
    (map-set podcast-formats
      { format-id: format-id }
      (merge format {
        title: title,
        description: description,
        category: category
      })
    )

    (ok true)
  )
)

;; Update format metadata (owner only)
(define-public (update-metadata
  (format-id uint)
  (tags (string-ascii 200))
  (website (string-ascii 100))
  (contact (string-ascii 100)))
  (let
    (
      (format (unwrap! (map-get? podcast-formats { format-id: format-id }) err-not-found))
      (caller tx-sender)
    )
    ;; Check ownership
    (asserts! (is-eq caller (get owner format)) err-unauthorized)

    ;; Update metadata
    (map-set format-metadata
      { format-id: format-id }
      {
        tags: tags,
        website: website,
        contact: contact
      }
    )

    (ok true)
  )
)

;; Deactivate a format (owner only)
(define-public (deactivate-format (format-id uint))
  (let
    (
      (format (unwrap! (map-get? podcast-formats { format-id: format-id }) err-not-found))
      (caller tx-sender)
    )
    ;; Check ownership
    (asserts! (is-eq caller (get owner format)) err-unauthorized)

    ;; Deactivate format
    (map-set podcast-formats
      { format-id: format-id }
      (merge format { is-active: false })
    )

    (ok true)
  )
)

;; Reactivate a format (owner only)
(define-public (reactivate-format (format-id uint))
  (let
    (
      (format (unwrap! (map-get? podcast-formats { format-id: format-id }) err-not-found))
      (caller tx-sender)
    )
    ;; Check ownership
    (asserts! (is-eq caller (get owner format)) err-unauthorized)

    ;; Reactivate format
    (map-set podcast-formats
      { format-id: format-id }
      (merge format { is-active: true })
    )

    (ok true)
  )
)

;; Transfer format ownership
(define-public (transfer-format (format-id uint) (new-owner principal))
  (let
    (
      (format (unwrap! (map-get? podcast-formats { format-id: format-id }) err-not-found))
      (caller tx-sender)
    )
    ;; Check ownership
    (asserts! (is-eq caller (get owner format)) err-unauthorized)

    ;; Remove old owner mapping
    (map-delete owner-formats { owner: caller, format-id: format-id })

    ;; Add new owner mapping
    (map-set owner-formats
      { owner: new-owner, format-id: format-id }
      { exists: true }
    )

    ;; Update format owner
    (map-set podcast-formats
      { format-id: format-id }
      (merge format { owner: new-owner })
    )

    (ok true)
  )
)

;; read only functions

;; Get format details
(define-read-only (get-format (format-id uint))
  (map-get? podcast-formats { format-id: format-id })
)

;; Get format metadata
(define-read-only (get-metadata (format-id uint))
  (map-get? format-metadata { format-id: format-id })
)

;; Check if user owns a specific format
(define-read-only (is-format-owner (owner principal) (format-id uint))
  (default-to false (get exists (map-get? owner-formats { owner: owner, format-id: format-id })))
)

;; Get total number of registered formats
(define-read-only (get-registry-count)
  (ok (var-get registry-count))
)

;; Get contract owner
(define-read-only (get-contract-owner)
  (ok contract-owner)
)

;; Check if format is active
(define-read-only (is-format-active (format-id uint))
  (match (map-get? podcast-formats { format-id: format-id })
    format (ok (get is-active format))
    err-not-found
  )
)
