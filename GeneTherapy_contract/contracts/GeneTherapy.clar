
;; title: GeneTherapy
;; version: 1.0.0
;; summary: A synthetic assets smart contract for tracking gene editing and personalized medicine advancements
;; description: This contract manages synthetic assets representing progress in gene therapy research,
;;              clinical trials, and personalized medicine developments. Each asset represents a specific
;;              advancement or milestone in the gene therapy field.

;; traits
;;

;; token definitions
(define-fungible-token gene-therapy-token)

;; constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-OWNER-ONLY (err u100))
(define-constant ERR-NOT-AUTHORIZED (err u101))
(define-constant ERR-ASSET-NOT-FOUND (err u102))
(define-constant ERR-INSUFFICIENT-BALANCE (err u103))
(define-constant ERR-INVALID-AMOUNT (err u104))
(define-constant ERR-ASSET-ALREADY-EXISTS (err u105))
(define-constant ERR-INVALID-PARAMETERS (err u106))

;; data vars
(define-data-var next-asset-id uint u1)
(define-data-var contract-paused bool false)

;; data maps
(define-map gene-therapy-assets
    { asset-id: uint }
    {
        name: (string-ascii 64),
        description: (string-ascii 256),
        research-phase: (string-ascii 32),
        target-condition: (string-ascii 64),
        price-per-share: uint,
        total-supply: uint,
        circulating-supply: uint,
        creator: principal,
        created-at: uint,
        last-updated: uint,
        verified: bool
    }
)

(define-map asset-holders
    { asset-id: uint, holder: principal }
    { balance: uint }
)

(define-map research-milestones
    { asset-id: uint, milestone-id: uint }
    {
        title: (string-ascii 128),
        description: (string-ascii 256),
        achieved: bool,
        achievement-date: (optional uint),
        impact-score: uint
    }
)

(define-map asset-metrics
    { asset-id: uint }
    {
        market-cap: uint,
        volume-24h: uint,
        holders-count: uint,
        milestone-completion-rate: uint
    }
)

;; public functions

;; Create a new gene therapy asset
(define-public (create-asset
    (name (string-ascii 64))
    (description (string-ascii 256))
    (research-phase (string-ascii 32))
    (target-condition (string-ascii 64))
    (price-per-share uint)
    (total-supply uint))
    (let ((asset-id (var-get next-asset-id)))
        (asserts! (not (var-get contract-paused)) ERR-NOT-AUTHORIZED)
        (asserts! (> total-supply u0) ERR-INVALID-PARAMETERS)
        (asserts! (> price-per-share u0) ERR-INVALID-PARAMETERS)
        (asserts! (> (len name) u0) ERR-INVALID-PARAMETERS)

        (map-set gene-therapy-assets
            { asset-id: asset-id }
            {
                name: name,
                description: description,
                research-phase: research-phase,
                target-condition: target-condition,
                price-per-share: price-per-share,
                total-supply: total-supply,
                circulating-supply: u0,
                creator: tx-sender,
                created-at: block-height,
                last-updated: block-height,
                verified: false
            }
        )

        (map-set asset-metrics
            { asset-id: asset-id }
            {
                market-cap: u0,
                volume-24h: u0,
                holders-count: u0,
                milestone-completion-rate: u0
            }
        )

        (var-set next-asset-id (+ asset-id u1))
        (ok asset-id)
    )
)

;; Purchase shares of a gene therapy asset
(define-public (purchase-shares (asset-id uint) (amount uint))
    (let ((asset (unwrap! (map-get? gene-therapy-assets { asset-id: asset-id }) ERR-ASSET-NOT-FOUND))
          (current-balance (default-to u0 (get balance (map-get? asset-holders { asset-id: asset-id, holder: tx-sender }))))
          (total-cost (* amount (get price-per-share asset))))

        (asserts! (not (var-get contract-paused)) ERR-NOT-AUTHORIZED)
        (asserts! (> amount u0) ERR-INVALID-AMOUNT)
        (asserts! (<= (+ (get circulating-supply asset) amount) (get total-supply asset)) ERR-INSUFFICIENT-BALANCE)

        ;; Transfer STX payment (in a real implementation, this would handle STX transfers)
        ;; For this example, we'll simulate the payment

        ;; Update holder balance
        (map-set asset-holders
            { asset-id: asset-id, holder: tx-sender }
            { balance: (+ current-balance amount) }
        )

        ;; Update asset circulating supply
        (map-set gene-therapy-assets
            { asset-id: asset-id }
            (merge asset {
                circulating-supply: (+ (get circulating-supply asset) amount),
                last-updated: block-height
            })
        )

        ;; Update metrics
        (update-asset-metrics asset-id)

        (ok amount)
    )
)

;; Verify an asset (only contract owner)
(define-public (verify-asset (asset-id uint))
    (let ((asset (unwrap! (map-get? gene-therapy-assets { asset-id: asset-id }) ERR-ASSET-NOT-FOUND)))
        (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-OWNER-ONLY)

        (map-set gene-therapy-assets
            { asset-id: asset-id }
            (merge asset {
                verified: true,
                last-updated: block-height
            })
        )
        (ok true)
    )
)

;; Add research milestone
(define-public (add-milestone
    (asset-id uint)
    (milestone-id uint)
    (title (string-ascii 128))
    (description (string-ascii 256))
    (impact-score uint))
    (let ((asset (unwrap! (map-get? gene-therapy-assets { asset-id: asset-id }) ERR-ASSET-NOT-FOUND)))
        (asserts! (is-eq tx-sender (get creator asset)) ERR-NOT-AUTHORIZED)
        (asserts! (<= impact-score u100) ERR-INVALID-PARAMETERS)

        (map-set research-milestones
            { asset-id: asset-id, milestone-id: milestone-id }
            {
                title: title,
                description: description,
                achieved: false,
                achievement-date: none,
                impact-score: impact-score
            }
        )
        (ok true)
    )
)

;; Mark milestone as achieved
(define-public (achieve-milestone (asset-id uint) (milestone-id uint))
    (let ((asset (unwrap! (map-get? gene-therapy-assets { asset-id: asset-id }) ERR-ASSET-NOT-FOUND))
          (milestone (unwrap! (map-get? research-milestones { asset-id: asset-id, milestone-id: milestone-id }) ERR-ASSET-NOT-FOUND)))

        (asserts! (is-eq tx-sender (get creator asset)) ERR-NOT-AUTHORIZED)
        (asserts! (not (get achieved milestone)) ERR-INVALID-PARAMETERS)

        (map-set research-milestones
            { asset-id: asset-id, milestone-id: milestone-id }
            (merge milestone {
                achieved: true,
                achievement-date: (some block-height)
            })
        )

        ;; Update asset metrics
        (update-asset-metrics asset-id)
        (ok true)
    )
)

;; Update research phase
(define-public (update-research-phase (asset-id uint) (new-phase (string-ascii 32)))
    (let ((asset (unwrap! (map-get? gene-therapy-assets { asset-id: asset-id }) ERR-ASSET-NOT-FOUND)))
        (asserts! (is-eq tx-sender (get creator asset)) ERR-NOT-AUTHORIZED)

        (map-set gene-therapy-assets
            { asset-id: asset-id }
            (merge asset {
                research-phase: new-phase,
                last-updated: block-height
            })
        )
        (ok true)
    )
)

;; Toggle contract pause (owner only)
(define-public (toggle-pause)
    (begin
        (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-OWNER-ONLY)
        (var-set contract-paused (not (var-get contract-paused)))
        (ok (var-get contract-paused))
    )
)

;; read only functions

;; Get asset details
(define-read-only (get-asset (asset-id uint))
    (map-get? gene-therapy-assets { asset-id: asset-id })
)

;; Get holder balance
(define-read-only (get-balance (asset-id uint) (holder principal))
    (default-to u0 (get balance (map-get? asset-holders { asset-id: asset-id, holder: holder })))
)

;; Get milestone details
(define-read-only (get-milestone (asset-id uint) (milestone-id uint))
    (map-get? research-milestones { asset-id: asset-id, milestone-id: milestone-id })
)

;; Get asset metrics
(define-read-only (get-asset-metrics (asset-id uint))
    (map-get? asset-metrics { asset-id: asset-id })
)

;; Get next asset ID
(define-read-only (get-next-asset-id)
    (var-get next-asset-id)
)

;; Check if contract is paused
(define-read-only (is-paused)
    (var-get contract-paused)
)

;; Get contract owner
(define-read-only (get-contract-owner)
    CONTRACT-OWNER
)

;; Calculate asset market cap
(define-read-only (calculate-market-cap (asset-id uint))
    (match (map-get? gene-therapy-assets { asset-id: asset-id })
        asset (* (get circulating-supply asset) (get price-per-share asset))
        u0
    )
)

;; private functions

;; Update asset metrics
(define-private (update-asset-metrics (asset-id uint))
    (let ((asset (unwrap-panic (map-get? gene-therapy-assets { asset-id: asset-id })))
          (current-metrics (unwrap-panic (map-get? asset-metrics { asset-id: asset-id }))))

        (map-set asset-metrics
            { asset-id: asset-id }
            (merge current-metrics {
                market-cap: (* (get circulating-supply asset) (get price-per-share asset))
            })
        )
        true
    )
)
