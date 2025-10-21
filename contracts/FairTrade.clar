;; title: FairTrade
;; version: 1.0.0
;; summary: Blockchain-based fair trade verification system

(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-OWNER-ONLY (err u100))
(define-constant ERR-NOT-FOUND (err u101))
(define-constant ERR-ALREADY-EXISTS (err u102))
(define-constant ERR-INVALID-CERTIFICATION (err u103))
(define-constant ERR-INVALID-PRODUCER (err u104))
(define-constant ERR-UNAUTHORIZED (err u105))
(define-constant ERR-EXPIRED-CERT (err u106))

(define-map producers
    { producer-id: uint }
    {
        name: (string-ascii 100),
        location: (string-ascii 100),
        certification-level: uint,
        is-active: bool,
        registered-at: uint,
        certified-by: principal
    }
)

(define-map products
    { product-id: uint }
    {
        name: (string-ascii 100),
        producer-id: uint,
        category: (string-ascii 50),
        fair-wage-amount: uint,
        labor-conditions-score: uint,
        environmental-score: uint,
        created-at: uint,
        qr-code-hash: (buff 32),
        is-certified: bool
    }
)

(define-map certifications
    { cert-id: uint }
    {
        producer-id: uint,
        certifier: principal,
        certification-type: (string-ascii 50),
        issued-at: uint,
        valid-until: uint,
        audit-score: uint,
        is-active: bool
    }
)

(define-map supply-chain
    { tracking-id: uint }
    {
        product-id: uint,
        stage: (string-ascii 50),
        location: (string-ascii 100),
        timestamp: uint,
        verified-by: principal,
        notes: (string-ascii 200)
    }
)

(define-map authorized-certifiers
    { certifier: principal }
    { is-authorized: bool, authorized-at: uint, revoked-at: uint }
)

(define-map products-by-producer
    { producer-id: uint, index: uint }
    { product-id: uint }
)

(define-map products-by-producer-count
    { producer-id: uint }
    { count: uint }
)

(define-map supply-by-product
    { product-id: uint, index: uint }
    { tracking-id: uint }
)

(define-map supply-by-product-count
    { product-id: uint }
    { count: uint }
)

(define-map producer-compliance-tiers
    { producer-id: uint }
    {
        tier-name: (string-ascii 20),
        last-updated: uint,
        is-compliant: bool
    }
)

(define-data-var next-producer-id uint u1)
(define-data-var next-product-id uint u1)
(define-data-var next-cert-id uint u1)
(define-data-var next-tracking-id uint u1)
(define-data-var total-producers uint u0)
(define-data-var total-products uint u0)

(define-public (authorize-certifier (certifier principal))
    (begin
        (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-OWNER-ONLY)
        (map-set authorized-certifiers { certifier: certifier }
            { is-authorized: true, authorized-at: stacks-block-height, revoked-at: u0 })
        (ok true)
    )
)

(define-public (register-producer (name (string-ascii 100)) (location (string-ascii 100)))
    (let ((producer-id (var-get next-producer-id)))
        (map-set producers { producer-id: producer-id }
            {
                name: name,
                location: location,
                certification-level: u0,
                is-active: true,
                registered-at: stacks-block-height,
                certified-by: tx-sender
            }
        )
        (var-set next-producer-id (+ producer-id u1))
        (var-set total-producers (+ (var-get total-producers) u1))
        (ok producer-id)
    )
)

(define-public (revoke-certifier (certifier principal))
    (begin
        (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-OWNER-ONLY)
        (let ((entry (map-get? authorized-certifiers { certifier: certifier })))
            (asserts! (is-some entry) ERR-NOT-FOUND)
            (map-set authorized-certifiers { certifier: certifier }
                (merge (unwrap-panic entry) { is-authorized: false, revoked-at: stacks-block-height })
            )
            (ok true)
        )
    )
)

(define-public (issue-certification 
    (producer-id uint) 
    (certification-type (string-ascii 50)) 
    (validity-period uint)
    (audit-score uint))
    (let ((cert-id (var-get next-cert-id)))
        (asserts! (is-some (map-get? authorized-certifiers { certifier: tx-sender })) ERR-UNAUTHORIZED)
        (asserts! (is-some (map-get? producers { producer-id: producer-id })) ERR-INVALID-PRODUCER)
        (asserts! (<= audit-score u100) ERR-INVALID-CERTIFICATION)
        
        (map-set certifications { cert-id: cert-id }
            {
                producer-id: producer-id,
                certifier: tx-sender,
                certification-type: certification-type,
                issued-at: stacks-block-height,
                valid-until: (+ stacks-block-height validity-period),
                audit-score: audit-score,
                is-active: true
            }
        )
        
        (map-set producers { producer-id: producer-id }
            (merge (unwrap-panic (map-get? producers { producer-id: producer-id }))
                { certification-level: audit-score }
            )
        )
        
        (var-set next-cert-id (+ cert-id u1))
        (ok cert-id)
    )
)

(define-public (register-product 
    (name (string-ascii 100))
    (producer-id uint)
    (category (string-ascii 50))
    (fair-wage-amount uint)
    (labor-conditions-score uint)
    (environmental-score uint)
    (qr-code-hash (buff 32)))
    (let ((product-id (var-get next-product-id)))
        (asserts! (is-some (map-get? producers { producer-id: producer-id })) ERR-INVALID-PRODUCER)
        (asserts! (<= labor-conditions-score u100) ERR-INVALID-CERTIFICATION)
        (asserts! (<= environmental-score u100) ERR-INVALID-CERTIFICATION)
        
        (map-set products { product-id: product-id }
            {
                name: name,
                producer-id: producer-id,
                category: category,
                fair-wage-amount: fair-wage-amount,
                labor-conditions-score: labor-conditions-score,
                environmental-score: environmental-score,
                created-at: stacks-block-height,
                qr-code-hash: qr-code-hash,
                is-certified: false
            }
        )
        
        (let ((p-count (default-to u0 (get count (map-get? products-by-producer-count { producer-id: producer-id })))))
            (map-set products-by-producer { producer-id: producer-id, index: p-count } { product-id: product-id })
            (map-set products-by-producer-count { producer-id: producer-id } { count: (+ p-count u1) })
        )
        
        (var-set next-product-id (+ product-id u1))
        (var-set total-products (+ (var-get total-products) u1))
        (ok product-id)
    )
)

(define-public (certify-product (product-id uint))
    (let ((product (unwrap! (map-get? products { product-id: product-id }) ERR-NOT-FOUND))
          (producer (unwrap! (map-get? producers { producer-id: (get producer-id product) }) ERR-NOT-FOUND)))
        
        (asserts! (is-some (map-get? authorized-certifiers { certifier: tx-sender })) ERR-UNAUTHORIZED)
        (asserts! (>= (get certification-level producer) u70) ERR-INVALID-CERTIFICATION)
        (asserts! (>= (get labor-conditions-score product) u70) ERR-INVALID-CERTIFICATION)
        (asserts! (>= (get environmental-score product) u70) ERR-INVALID-CERTIFICATION)
        
        (map-set products { product-id: product-id }
            (merge product { is-certified: true })
        )
        (ok true)
    )
)

(define-public (add-supply-chain-entry 
    (product-id uint)
    (stage (string-ascii 50))
    (location (string-ascii 100))
    (notes (string-ascii 200)))
    (let ((tracking-id (var-get next-tracking-id)))
        (asserts! (is-some (map-get? products { product-id: product-id })) ERR-NOT-FOUND)
        
        (map-set supply-chain { tracking-id: tracking-id }
            {
                product-id: product-id,
                stage: stage,
                location: location,
                timestamp: stacks-block-height,
                verified-by: tx-sender,
                notes: notes
            }
        )
        
        (let ((s-count (default-to u0 (get count (map-get? supply-by-product-count { product-id: product-id })))))
            (map-set supply-by-product { product-id: product-id, index: s-count } { tracking-id: tracking-id })
            (map-set supply-by-product-count { product-id: product-id } { count: (+ s-count u1) })
        )
        
        (var-set next-tracking-id (+ tracking-id u1))
        (ok tracking-id)
    )
)

(define-read-only (get-product-info (product-id uint))
    (map-get? products { product-id: product-id })
)

(define-read-only (get-producer-info (producer-id uint))
    (map-get? producers { producer-id: producer-id })
)

(define-read-only (get-certification-info (cert-id uint))
    (map-get? certifications { cert-id: cert-id })
)

(define-read-only (get-supply-chain-entry (tracking-id uint))
    (map-get? supply-chain { tracking-id: tracking-id })
)

(define-read-only (verify-product-authenticity (product-id uint) (qr-hash (buff 32)))
    (match (map-get? products { product-id: product-id })
        product (is-eq (get qr-code-hash product) qr-hash)
        false
    )
)

(define-read-only (is-certification-valid (cert-id uint))
    (match (map-get? certifications { cert-id: cert-id })
        cert (and 
            (get is-active cert)
            (< stacks-block-height (get valid-until cert))
        )
        false
    )
)

(define-read-only (get-fair-trade-score (product-id uint))
    (match (map-get? products { product-id: product-id })
        product 
        (let ((producer (unwrap! (map-get? producers { producer-id: (get producer-id product) }) (some u0))))
            (some (/ 
                (+ 
                    (get certification-level producer)
                    (get labor-conditions-score product)
                    (get environmental-score product)
                ) 
                u3
            ))
        )
        none
    )
)

(define-read-only (get-contract-stats)
    {
        total-producers: (var-get total-producers),
        total-products: (var-get total-products),
        next-product-id: (var-get next-product-id),
        next-producer-id: (var-get next-producer-id),
        contract-owner: CONTRACT-OWNER
    }
)

(define-read-only (is-authorized-certifier (certifier principal))
    (default-to false (get is-authorized (map-get? authorized-certifiers { certifier: certifier })))
)

(define-read-only (get-producer-product-count (producer-id uint))
    (default-to u0 (get count (map-get? products-by-producer-count { producer-id: producer-id })))
)

(define-read-only (get-producer-product-id-by-index (producer-id uint) (index uint))
    (match (map-get? products-by-producer-count { producer-id: producer-id })
        c (if (< index (get count c))
                (some (get product-id (unwrap-panic (map-get? products-by-producer { producer-id: producer-id, index: index }))))
                none)
        none
    )
)

(define-read-only (get-product-supply-count (product-id uint))
    (default-to u0 (get count (map-get? supply-by-product-count { product-id: product-id })))
)

(define-read-only (get-product-tracking-id-by-index (product-id uint) (index uint))
    (match (map-get? supply-by-product-count { product-id: product-id })
        c (if (< index (get count c))
                (some (get tracking-id (unwrap-panic (map-get? supply-by-product { product-id: product-id, index: index }))))
                none)
        none
    )
)

(define-public (update-producer-tier (producer-id uint))
    (let
        (
            (producer-info (unwrap! (map-get? producers { producer-id: producer-id }) ERR-NOT-FOUND))
            (cert-level (get certification-level producer-info))
            (tier-name (if (>= cert-level u90)
                "Platinum"
                (if (>= cert-level u80)
                    "Gold"
                    (if (>= cert-level u70)
                        "Silver"
                        (if (>= cert-level u60)
                            "Bronze"
                            "None")))))
            (is-compliant (>= cert-level u70))
        )
        (map-set producer-compliance-tiers
            { producer-id: producer-id }
            {
                tier-name: tier-name,
                last-updated: stacks-block-height,
                is-compliant: is-compliant
            }
        )
        (ok true)
    )
)

(define-read-only (get-producer-tier (producer-id uint))
    (map-get? producer-compliance-tiers { producer-id: producer-id })
)

(define-read-only (get-producer-compliance-status (producer-id uint))
    (let
        (
            (tier-data (map-get? producer-compliance-tiers { producer-id: producer-id }))
        )
        (ok {
            is-compliant: (default-to false (get is-compliant tier-data)),
            tier: (default-to "None" (get tier-name tier-data))
        })
    )
)
