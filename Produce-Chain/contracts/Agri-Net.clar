;; AgriTrace: Comprehensive Agricultural Supply Chain Management Platform
;; 
;; A complete blockchain-based solution for agricultural product traceability that enables
;; transparent tracking from farm to consumer. This smart contract facilitates secure
;; stakeholder management, real-time product lifecycle monitoring, quality assurance
;; protocols, ownership transfers, geographic tracking, and immutable audit trails.
;; 
;; Key Features:
;; - Multi-role stakeholder authentication and reputation management
;; - End-to-end product lifecycle tracking with status transitions
;; - Quality assessment and certification compliance monitoring
;; - Real-time geographic location updates and movement tracking
;; - Secure ownership transfers with complete audit trails
;; - Market valuation tracking and pricing transparency
;; - Comprehensive transaction history and compliance reporting

;; SYSTEM CONSTANTS AND ERROR DEFINITIONS

(define-constant contract-owner tx-sender)

;; Error code definitions for system failures and validation
(define-constant ERR-UNAUTHORIZED-ACCESS (err u1))
(define-constant ERR-PRODUCT-NOT-FOUND (err u2))
(define-constant ERR-INVALID-STATUS-TRANSITION (err u3))
(define-constant ERR-RECORD-ALREADY-EXISTS (err u4))
(define-constant ERR-INVALID-INPUT-DATA (err u5))
(define-constant ERR-STAKEHOLDER-INACTIVE (err u6))
(define-constant ERR-INSUFFICIENT-REPUTATION (err u7))

;; System configuration constants
(define-constant default-quality-threshold u60)
(define-constant maximum-reputation-score u100)
(define-constant minimum-reputation-score u0)
(define-constant contract-deployment-block block-height)
(define-constant max-product-id u1000000) ;; Maximum allowed product ID

;; GLOBAL STATE VARIABLES

(define-data-var quality-score-minimum-threshold uint default-quality-threshold)
(define-data-var total-supply-chain-events uint u0)
(define-data-var system-initialization-timestamp uint contract-deployment-block)

;; CORE DATA STRUCTURES AND MAPPINGS

;; Comprehensive stakeholder registry with role-based permissions
(define-map registered-stakeholders
    principal
    {
        role-type: (string-ascii 30),
        is-active: bool,
        reputation-level: uint,
        registration-block: uint,
        last-activity-block: uint
    }
)

;; Complete agricultural product information catalog
(define-map agricultural-products
    uint  ;; product-unique-id
    {
        product-description: (string-ascii 50),
        original-producer: principal,
        current-owner: principal,
        lifecycle-status: (string-ascii 30),
        quality-rating: uint,
        creation-block: uint,
        geographic-location: (string-ascii 100),
        market-price: uint,
        certified-quality: bool,
        category-type: (string-ascii 30),
        last-updated-block: uint
    }
)

;; Detailed transaction and event history tracking
(define-map supply-chain-events
    {product-id: uint, event-sequence: uint}
    {
        initiator-address: principal,
        recipient-address: principal,
        event-type: (string-ascii 30),
        timestamp-block: uint,
        event-description: (string-ascii 200),
        verification-confirmed: bool,
        transaction-value: uint
    }
)

;; Quality inspection and assessment records
(define-map quality-assessments
    {product-id: uint, assessment-number: uint}
    {
        inspector-address: principal,
        assessment-timestamp: uint,
        quality-score: uint,
        inspection-notes: (string-ascii 200),
        compliance-status: bool,
        certification-level: (string-ascii 30)
    }
)

;; Geographic movement and location history
(define-map location-history
    {product-id: uint, location-update-sequence: uint}
    {
        updated-by: principal,
        new-coordinates: (string-ascii 100),
        movement-timestamp: uint,
        movement-description: (string-ascii 150),
        transportation-method: (string-ascii 50)
    }
)

;; PUBLIC READ-ONLY QUERY FUNCTIONS

(define-read-only (get-product-details (product-unique-id uint))
    (map-get? agricultural-products product-unique-id)
)

(define-read-only (get-stakeholder-info (stakeholder-address principal))
    (map-get? registered-stakeholders stakeholder-address)
)

(define-read-only (get-supply-chain-event 
    (product-unique-id uint) 
    (event-sequence-number uint))
    (map-get? supply-chain-events 
        {product-id: product-unique-id, 
         event-sequence: event-sequence-number})
)

(define-read-only (get-quality-assessment-record
    (product-unique-id uint)
    (assessment-sequence-number uint))
    (map-get? quality-assessments
        {product-id: product-unique-id,
         assessment-number: assessment-sequence-number})
)

(define-read-only (get-location-update-record
    (product-unique-id uint)
    (location-sequence-number uint))
    (map-get? location-history
        {product-id: product-unique-id,
         location-update-sequence: location-sequence-number})
)

(define-read-only (get-current-quality-threshold)
    (var-get quality-score-minimum-threshold)
)

(define-read-only (get-total-events-count)
    (var-get total-supply-chain-events)
)

(define-read-only (get-system-initialization-info)
    {
        deployment-block: (var-get system-initialization-timestamp),
        contract-owner: contract-owner,
        current-quality-threshold: (var-get quality-score-minimum-threshold)
    }
)

;; PRIVATE UTILITY AND VALIDATION FUNCTIONS

(define-private (is-stakeholder-active (stakeholder-address principal))
    (match (map-get? registered-stakeholders stakeholder-address)
        stakeholder-data (get is-active stakeholder-data)
        false
    )
)

(define-private (generate-next-event-id)
    (begin
        (var-set total-supply-chain-events 
            (+ (var-get total-supply-chain-events) u1))
        (var-get total-supply-chain-events)
    )
)

(define-private (check-stakeholder-permissions 
    (stakeholder-address principal)
    (required-reputation-minimum uint))
    (match (map-get? registered-stakeholders stakeholder-address)
        stakeholder-data 
        (and 
            (get is-active stakeholder-data)
            (>= (get reputation-level stakeholder-data) required-reputation-minimum)
        )
        false
    )
)

(define-private (validate-text-input-short (input-text (string-ascii 30)))
    (and (>= (len input-text) u1) (<= (len input-text) u30))
)

(define-private (validate-text-input-medium (input-text (string-ascii 50)))
    (and (>= (len input-text) u1) (<= (len input-text) u50))
)

(define-private (validate-text-input-long (input-text (string-ascii 200)))
    (and (>= (len input-text) u1) (<= (len input-text) u200))
)

(define-private (validate-coordinate-string (coordinates (string-ascii 100)))
    (and (>= (len coordinates) u1) (<= (len coordinates) u100))
)

(define-private (validate-numeric-input (numeric-value uint))
    (< numeric-value u340282366920938463463374607431768211455)
)

(define-private (validate-quality-score (score uint))
    (and (>= score minimum-reputation-score) (<= score maximum-reputation-score))
)

(define-private (validate-product-id (product-id uint))
    (and (> product-id u0) (<= product-id max-product-id))
)

(define-private (is-product-owner (product-id uint) (potential-owner principal))
    (match (map-get? agricultural-products product-id)
        product-data (is-eq (get current-owner product-data) potential-owner)
        false
    )
)

;; ADMINISTRATIVE AND SYSTEM MANAGEMENT FUNCTIONS

(define-public (register-supply-chain-participant 
    (participant-address principal) 
    (participant-role (string-ascii 30))
    (initial-reputation uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) ERR-UNAUTHORIZED-ACCESS)
        (asserts! (is-none (map-get? registered-stakeholders participant-address)) 
            ERR-RECORD-ALREADY-EXISTS)
        (asserts! (validate-text-input-short participant-role) ERR-INVALID-INPUT-DATA)
        (asserts! (validate-quality-score initial-reputation) ERR-INVALID-INPUT-DATA)
        
        (map-set registered-stakeholders 
            participant-address
            {
                role-type: participant-role,
                is-active: true,
                reputation-level: initial-reputation,
                registration-block: block-height,
                last-activity-block: block-height
            }
        )
        (ok true)
    )
)

(define-public (update-stakeholder-status 
    (participant-address principal) 
    (new-active-status bool))
    (begin
        (asserts! (is-eq tx-sender contract-owner) ERR-UNAUTHORIZED-ACCESS)
        (asserts! (is-some (map-get? registered-stakeholders participant-address)) 
            ERR-PRODUCT-NOT-FOUND)
        
        (map-set registered-stakeholders 
            participant-address
            (merge (unwrap-panic (map-get? registered-stakeholders participant-address))
                  {is-active: new-active-status, last-activity-block: block-height})
        )
        (ok true)
    )
)

(define-public (adjust-quality-threshold (new-threshold uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) ERR-UNAUTHORIZED-ACCESS)
        (asserts! (validate-quality-score new-threshold) ERR-INVALID-INPUT-DATA)
        (var-set quality-score-minimum-threshold new-threshold)
        (ok true)
    )
)

(define-public (update-stakeholder-reputation 
    (participant-address principal) 
    (new-reputation-score uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) ERR-UNAUTHORIZED-ACCESS)
        (asserts! (is-some (map-get? registered-stakeholders participant-address)) 
            ERR-PRODUCT-NOT-FOUND)
        (asserts! (validate-quality-score new-reputation-score) ERR-INVALID-INPUT-DATA)
        
        (map-set registered-stakeholders 
            participant-address
            (merge (unwrap-panic (map-get? registered-stakeholders participant-address))
                  {reputation-level: new-reputation-score, last-activity-block: block-height})
        )
        (ok true)
    )
)

;; PRODUCT LIFECYCLE AND INVENTORY MANAGEMENT

(define-public (create-agricultural-product 
    (product-unique-id uint)
    (product-description (string-ascii 50))
    (initial-coordinates (string-ascii 100))
    (initial-market-value uint)
    (product-category (string-ascii 30)))
    (let ((producer-address tx-sender))
        (begin
            (asserts! (is-stakeholder-active producer-address) ERR-STAKEHOLDER-INACTIVE)
            (asserts! (validate-product-id product-unique-id) ERR-INVALID-INPUT-DATA)
            (asserts! (is-none (map-get? agricultural-products product-unique-id)) 
                ERR-RECORD-ALREADY-EXISTS)
            (asserts! (validate-text-input-medium product-description) ERR-INVALID-INPUT-DATA)
            (asserts! (validate-coordinate-string initial-coordinates) ERR-INVALID-INPUT-DATA)
            (asserts! (validate-numeric-input initial-market-value) ERR-INVALID-INPUT-DATA)
            (asserts! (validate-text-input-short product-category) ERR-INVALID-INPUT-DATA)
            
            ;; Create product record
            (map-set agricultural-products
                product-unique-id
                {
                    product-description: product-description,
                    original-producer: producer-address,
                    current-owner: producer-address,
                    lifecycle-status: "created",
                    quality-rating: maximum-reputation-score,
                    creation-block: block-height,
                    geographic-location: initial-coordinates,
                    market-price: initial-market-value,
                    certified-quality: false,
                    category-type: product-category,
                    last-updated-block: block-height
                }
            )
            
            ;; Record creation event
            (map-set supply-chain-events
                {product-id: product-unique-id, 
                 event-sequence: (generate-next-event-id)}
                {
                    initiator-address: producer-address,
                    recipient-address: producer-address,
                    event-type: "product-creation",
                    timestamp-block: block-height,
                    event-description: "New agricultural product registered in supply chain system",
                    verification-confirmed: true,
                    transaction-value: initial-market-value
                }
            )
            (ok true)
        )
    )
)

(define-public (update-product-lifecycle-status 
    (product-unique-id uint)
    (new-status (string-ascii 30))
    (status-update-notes (string-ascii 200)))
    (let (
        (authorized-user tx-sender)
        (current-product (unwrap! (map-get? agricultural-products product-unique-id) 
            ERR-PRODUCT-NOT-FOUND))
        )
        (begin
            (asserts! (validate-product-id product-unique-id) ERR-INVALID-INPUT-DATA)
            (asserts! (is-stakeholder-active authorized-user) ERR-STAKEHOLDER-INACTIVE)
            (asserts! (is-product-owner product-unique-id authorized-user) ERR-UNAUTHORIZED-ACCESS)
            (asserts! (validate-text-input-short new-status) ERR-INVALID-INPUT-DATA)
            (asserts! (validate-text-input-long status-update-notes) ERR-INVALID-INPUT-DATA)
            
            ;; Update product status
            (map-set agricultural-products
                product-unique-id
                (merge current-product {
                    lifecycle-status: new-status,
                    last-updated-block: block-height
                })
            )
            
            ;; Log status change event
            (map-set supply-chain-events
                {product-id: product-unique-id, 
                 event-sequence: (generate-next-event-id)}
                {
                    initiator-address: authorized-user,
                    recipient-address: authorized-user,
                    event-type: "status-update",
                    timestamp-block: block-height,
                    event-description: status-update-notes,
                    verification-confirmed: true,
                    transaction-value: (get market-price current-product)
                }
            )
            (ok true)
        )
    )
)

(define-public (transfer-product-ownership
    (product-unique-id uint)
    (new-owner-address principal)
    (transfer-documentation (string-ascii 200))
    (transfer-value uint))
    (let (
        (current-owner-address tx-sender)
        (product-record (unwrap! (map-get? agricultural-products product-unique-id) 
            ERR-PRODUCT-NOT-FOUND))
        )
        (begin
            (asserts! (validate-product-id product-unique-id) ERR-INVALID-INPUT-DATA)
            (asserts! (is-stakeholder-active current-owner-address) ERR-STAKEHOLDER-INACTIVE)
            (asserts! (is-stakeholder-active new-owner-address) ERR-STAKEHOLDER-INACTIVE)
            (asserts! (is-product-owner product-unique-id current-owner-address) ERR-UNAUTHORIZED-ACCESS)
            (asserts! (validate-text-input-long transfer-documentation) ERR-INVALID-INPUT-DATA)
            (asserts! (validate-numeric-input transfer-value) ERR-INVALID-INPUT-DATA)
            
            ;; Transfer ownership
            (map-set agricultural-products
                product-unique-id
                (merge product-record {
                    current-owner: new-owner-address,
                    lifecycle-status: "ownership-transferred",
                    market-price: transfer-value,
                    last-updated-block: block-height
                })
            )
            
            ;; Record ownership transfer
            (map-set supply-chain-events
                {product-id: product-unique-id, 
                 event-sequence: (generate-next-event-id)}
                {
                    initiator-address: current-owner-address,
                    recipient-address: new-owner-address,
                    event-type: "ownership-transfer",
                    timestamp-block: block-height,
                    event-description: transfer-documentation,
                    verification-confirmed: true,
                    transaction-value: transfer-value
                }
            )
            (ok true)
        )
    )
)

;; QUALITY ASSURANCE AND CERTIFICATION MANAGEMENT

(define-public (perform-quality-inspection
    (product-unique-id uint)
    (quality-score uint)
    (inspection-notes (string-ascii 200))
    (certification-type (string-ascii 30)))
    (let (
        (inspector-address tx-sender)
        (product-record (unwrap! (map-get? agricultural-products product-unique-id) 
            ERR-PRODUCT-NOT-FOUND))
        (assessment-id (generate-next-event-id))
        )
        (begin
            (asserts! (validate-product-id product-unique-id) ERR-INVALID-INPUT-DATA)
            (asserts! (check-stakeholder-permissions inspector-address u80) ERR-INSUFFICIENT-REPUTATION)
            (asserts! (validate-quality-score quality-score) ERR-INVALID-INPUT-DATA)
            (asserts! (validate-text-input-long inspection-notes) ERR-INVALID-INPUT-DATA)
            (asserts! (validate-text-input-short certification-type) ERR-INVALID-INPUT-DATA)
            
            ;; Update product quality rating
            (map-set agricultural-products
                product-unique-id
                (merge product-record {
                    quality-rating: quality-score,
                    certified-quality: (>= quality-score (var-get quality-score-minimum-threshold)),
                    lifecycle-status: "quality-assessed",
                    last-updated-block: block-height
                })
            )
            
            ;; Record quality assessment
            (map-set quality-assessments
                {product-id: product-unique-id, 
                 assessment-number: assessment-id}
                {
                    inspector-address: inspector-address,
                    assessment-timestamp: block-height,
                    quality-score: quality-score,
                    inspection-notes: inspection-notes,
                    compliance-status: (>= quality-score (var-get quality-score-minimum-threshold)),
                    certification-level: certification-type
                }
            )
            
            ;; Log inspection event
            (map-set supply-chain-events
                {product-id: product-unique-id, 
                 event-sequence: (generate-next-event-id)}
                {
                    initiator-address: inspector-address,
                    recipient-address: (get current-owner product-record),
                    event-type: "quality-inspection",
                    timestamp-block: block-height,
                    event-description: inspection-notes,
                    verification-confirmed: true,
                    transaction-value: u0
                }
            )
            (ok true)
        )
    )
)

;; GEOGRAPHIC TRACKING AND LOGISTICS MANAGEMENT

(define-public (update-product-location
    (product-unique-id uint)
    (new-coordinates (string-ascii 100))
    (movement-description (string-ascii 150))
    (transport-method (string-ascii 50)))
    (let (
        (authorized-user tx-sender)
        (product-record (unwrap! (map-get? agricultural-products product-unique-id) 
            ERR-PRODUCT-NOT-FOUND))
        (location-update-id (generate-next-event-id))
        )
        (begin
            (asserts! (validate-product-id product-unique-id) ERR-INVALID-INPUT-DATA)
            (asserts! (is-stakeholder-active authorized-user) ERR-STAKEHOLDER-INACTIVE)
            (asserts! (is-product-owner product-unique-id authorized-user) ERR-UNAUTHORIZED-ACCESS)
            (asserts! (validate-coordinate-string new-coordinates) ERR-INVALID-INPUT-DATA)
            (asserts! (validate-text-input-long movement-description) ERR-INVALID-INPUT-DATA)
            (asserts! (validate-text-input-medium transport-method) ERR-INVALID-INPUT-DATA)
            
            ;; Update product location
            (map-set agricultural-products
                product-unique-id
                (merge product-record {
                    geographic-location: new-coordinates,
                    lifecycle-status: "in-transit",
                    last-updated-block: block-height
                })
            )
            
            ;; Record location update
            (map-set location-history
                {product-id: product-unique-id, 
                 location-update-sequence: location-update-id}
                {
                    updated-by: authorized-user,
                    new-coordinates: new-coordinates,
                    movement-timestamp: block-height,
                    movement-description: movement-description,
                    transportation-method: transport-method
                }
            )
            
            ;; Log movement event
            (map-set supply-chain-events
                {product-id: product-unique-id, 
                 event-sequence: (generate-next-event-id)}
                {
                    initiator-address: authorized-user,
                    recipient-address: authorized-user,
                    event-type: "location-update",
                    timestamp-block: block-height,
                    event-description: movement-description,
                    verification-confirmed: true,
                    transaction-value: u0
                }
            )
            (ok true)
        )
    )
)

;; MARKET VALUATION AND PRICING MANAGEMENT

(define-public (update-market-valuation
    (product-unique-id uint)
    (new-market-price uint)
    (valuation-justification (string-ascii 200)))
    (let (
        (authorized-user tx-sender)
        (product-record (unwrap! (map-get? agricultural-products product-unique-id) 
            ERR-PRODUCT-NOT-FOUND))
        )
        (begin
            (asserts! (validate-product-id product-unique-id) ERR-INVALID-INPUT-DATA)
            (asserts! (check-stakeholder-permissions authorized-user u70) ERR-INSUFFICIENT-REPUTATION)
            (asserts! (validate-numeric-input new-market-price) ERR-INVALID-INPUT-DATA)
            (asserts! (validate-text-input-long valuation-justification) ERR-INVALID-INPUT-DATA)
            
            ;; Update market valuation
            (map-set agricultural-products
                product-unique-id
                (merge product-record {
                    market-price: new-market-price,
                    last-updated-block: block-height
                })
            )
            
            ;; Record valuation change
            (map-set supply-chain-events
                {product-id: product-unique-id, 
                 event-sequence: (generate-next-event-id)}
                {
                    initiator-address: authorized-user,
                    recipient-address: (get current-owner product-record),
                    event-type: "price-update",
                    timestamp-block: block-height,
                    event-description: valuation-justification,
                    verification-confirmed: true,
                    transaction-value: new-market-price
                }
            )
            (ok true)
        )
    )
)