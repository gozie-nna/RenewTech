;; title: RenewTech
;; version: 1.0.0
;; summary: Protocol for securing clean energy technology and sustainable innovation patents on-chain
;; description: A decentralized patent registry for clean energy and sustainable innovation technologies,
;;              enabling inventors to register, verify, and license their intellectual property on the blockchain.

;; traits
;;

;; token definitions
;;

;; constants
;;
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-invalid-patent (err u104))
(define-constant err-patent-not-active (err u105))
(define-constant err-invalid-license (err u106))
(define-constant err-insufficient-payment (err u107))

;; data vars
;;
(define-data-var patent-counter uint u0)
(define-data-var license-counter uint u0)
(define-data-var platform-fee-percentage uint u2) ;; 2% platform fee

;; data maps
;;
(define-map patents
  { patent-id: uint }
  {
    inventor: principal,
    title: (string-ascii 256),
    description: (string-ascii 1024),
    patent-hash: (buff 32),
    category: (string-ascii 64),
    registration-date: uint,
    expiration-date: uint,
    is-active: bool,
    royalty-percentage: uint,
    license-count: uint
  }
)

(define-map patent-ownership
  { patent-id: uint, owner: principal }
  { shares: uint }
)

(define-map licenses
  { license-id: uint }
  {
    patent-id: uint,
    licensee: principal,
    licensor: principal,
    license-type: (string-ascii 32),
    start-date: uint,
    end-date: uint,
    payment-amount: uint,
    is-active: bool
  }
)

(define-map patent-licenses
  { patent-id: uint, licensee: principal }
  { license-id: uint }
)

(define-map inventor-patents
  { inventor: principal, index: uint }
  { patent-id: uint }
)

(define-map inventor-patent-count
  { inventor: principal }
  { count: uint }
)

;; public functions
;;

;; Register a new patent
(define-public (register-patent
  (title (string-ascii 256))
  (description (string-ascii 1024))
  (patent-hash (buff 32))
  (category (string-ascii 64))
  (duration-blocks uint)
  (royalty-percentage uint))
  (let
    (
      (new-patent-id (+ (var-get patent-counter) u1))
      (current-height stacks-block-height)
      (inventor-count (default-to u0 (get count (map-get? inventor-patent-count { inventor: tx-sender }))))
    )
    ;; Validate inputs
    (asserts! (<= royalty-percentage u100) err-invalid-patent)
    (asserts! (> duration-blocks u0) err-invalid-patent)

    ;; Create patent record
    (map-set patents
      { patent-id: new-patent-id }
      {
        inventor: tx-sender,
        title: title,
        description: description,
        patent-hash: patent-hash,
        category: category,
        registration-date: current-height,
        expiration-date: (+ current-height duration-blocks),
        is-active: true,
        royalty-percentage: royalty-percentage,
        license-count: u0
      }
    )

    ;; Set initial ownership (100% to inventor)
    (map-set patent-ownership
      { patent-id: new-patent-id, owner: tx-sender }
      { shares: u100 }
    )

    ;; Track inventor's patents
    (map-set inventor-patents
      { inventor: tx-sender, index: inventor-count }
      { patent-id: new-patent-id }
    )

    (map-set inventor-patent-count
      { inventor: tx-sender }
      { count: (+ inventor-count u1) }
    )

    ;; Update counter
    (var-set patent-counter new-patent-id)

    (ok new-patent-id)
  )
)

;; Request a license for a patent
(define-public (request-license
  (patent-id uint)
  (license-type (string-ascii 32))
  (duration-blocks uint)
  (payment uint))
  (let
    (
      (patent (unwrap! (map-get? patents { patent-id: patent-id }) err-not-found))
      (new-license-id (+ (var-get license-counter) u1))
      (current-height stacks-block-height)
      (licensor (get inventor patent))
      (royalty-amount (/ (* payment (get royalty-percentage patent)) u100))
      (platform-fee (/ (* payment (var-get platform-fee-percentage)) u100))
      (licensor-amount (- payment (+ royalty-amount platform-fee)))
    )
    ;; Validate patent is active and not expired
    (asserts! (get is-active patent) err-patent-not-active)
    (asserts! (< current-height (get expiration-date patent)) err-patent-not-active)
    (asserts! (> payment u0) err-insufficient-payment)

    ;; Transfer payment to licensor
    (try! (stx-transfer? licensor-amount tx-sender licensor))

    ;; Transfer platform fee to contract owner
    (try! (stx-transfer? platform-fee tx-sender contract-owner))

    ;; Create license record
    (map-set licenses
      { license-id: new-license-id }
      {
        patent-id: patent-id,
        licensee: tx-sender,
        licensor: licensor,
        license-type: license-type,
        start-date: current-height,
        end-date: (+ current-height duration-blocks),
        payment-amount: payment,
        is-active: true
      }
    )

    ;; Link license to patent and licensee
    (map-set patent-licenses
      { patent-id: patent-id, licensee: tx-sender }
      { license-id: new-license-id }
    )

    ;; Update patent license count
    (map-set patents
      { patent-id: patent-id }
      (merge patent { license-count: (+ (get license-count patent) u1) })
    )

    ;; Update counter
    (var-set license-counter new-license-id)

    (ok new-license-id)
  )
)

;; Transfer patent ownership
(define-public (transfer-patent-ownership
  (patent-id uint)
  (new-owner principal)
  (shares uint))
  (let
    (
      (patent (unwrap! (map-get? patents { patent-id: patent-id }) err-not-found))
      (current-ownership (unwrap! (map-get? patent-ownership { patent-id: patent-id, owner: tx-sender }) err-unauthorized))
    )
    ;; Verify sender owns the patent
    (asserts! (is-eq tx-sender (get inventor patent)) err-unauthorized)
    (asserts! (<= shares u100) err-invalid-patent)

    ;; Transfer ownership shares
    (map-set patent-ownership
      { patent-id: patent-id, owner: new-owner }
      { shares: shares }
    )

    (ok true)
  )
)

;; Deactivate a patent (only by inventor)
(define-public (deactivate-patent (patent-id uint))
  (let
    (
      (patent (unwrap! (map-get? patents { patent-id: patent-id }) err-not-found))
    )
    ;; Verify sender is the inventor
    (asserts! (is-eq tx-sender (get inventor patent)) err-unauthorized)

    ;; Deactivate patent
    (map-set patents
      { patent-id: patent-id }
      (merge patent { is-active: false })
    )

    (ok true)
  )
)

;; Revoke a license (only by licensor)
(define-public (revoke-license (license-id uint))
  (let
    (
      (license (unwrap! (map-get? licenses { license-id: license-id }) err-not-found))
    )
    ;; Verify sender is the licensor
    (asserts! (is-eq tx-sender (get licensor license)) err-unauthorized)

    ;; Revoke license
    (map-set licenses
      { license-id: license-id }
      (merge license { is-active: false })
    )

    (ok true)
  )
)

;; Update platform fee (only contract owner)
(define-public (update-platform-fee (new-fee-percentage uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (<= new-fee-percentage u10) err-invalid-patent) ;; Max 10% fee
    (var-set platform-fee-percentage new-fee-percentage)
    (ok true)
  )
)

;; read only functions
;;

;; Get patent details
(define-read-only (get-patent (patent-id uint))
  (map-get? patents { patent-id: patent-id })
)

;; Get patent ownership
(define-read-only (get-patent-ownership (patent-id uint) (owner principal))
  (map-get? patent-ownership { patent-id: patent-id, owner: owner })
)

;; Get license details
(define-read-only (get-license (license-id uint))
  (map-get? licenses { license-id: license-id })
)

;; Check if address has valid license for patent
(define-read-only (has-valid-license (patent-id uint) (licensee principal))
  (match (map-get? patent-licenses { patent-id: patent-id, licensee: licensee })
    license-record
      (match (map-get? licenses { license-id: (get license-id license-record) })
        license
          (and
            (get is-active license)
            (< stacks-block-height (get end-date license))
          )
        false
      )
    false
  )
)

;; Get patent count
(define-read-only (get-patent-count)
  (var-get patent-counter)
)

;; Get license count
(define-read-only (get-license-count)
  (var-get license-counter)
)

;; Get platform fee percentage
(define-read-only (get-platform-fee)
  (var-get platform-fee-percentage)
)

;; Get inventor's patent by index
(define-read-only (get-inventor-patent (inventor principal) (index uint))
  (map-get? inventor-patents { inventor: inventor, index: index })
)

;; Get inventor's patent count
(define-read-only (get-inventor-patent-count (inventor principal))
  (default-to u0 (get count (map-get? inventor-patent-count { inventor: inventor })))
)

;; Verify patent authenticity by hash
(define-read-only (verify-patent-hash (patent-id uint) (hash (buff 32)))
  (match (map-get? patents { patent-id: patent-id })
    patent
      (is-eq (get patent-hash patent) hash)
    false
  )
)

;; private functions
;;
