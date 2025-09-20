
;; title: DevelopmentChain
;; version: 1.0.0
;; summary: A transparent system for land use changes and construction permit approvals
;; description: This contract manages land parcels, permits, and ensures transparent governance of development activities

;; traits
;;

;; token definitions
;;

;; constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u100))
(define-constant ERR_NOT_FOUND (err u101))
(define-constant ERR_ALREADY_EXISTS (err u102))
(define-constant ERR_INVALID_STATUS (err u103))
(define-constant ERR_INVALID_PARCEL (err u104))

;; Permit status types
(define-constant STATUS_PENDING u0)
(define-constant STATUS_APPROVED u1)
(define-constant STATUS_REJECTED u2)
(define-constant STATUS_REVOKED u3)

;; Land use types
(define-constant LAND_USE_RESIDENTIAL u0)
(define-constant LAND_USE_COMMERCIAL u1)
(define-constant LAND_USE_INDUSTRIAL u2)
(define-constant LAND_USE_AGRICULTURAL u3)
(define-constant LAND_USE_MIXED u4)

;; data vars
(define-data-var permit-id-nonce uint u0)
(define-data-var parcel-id-nonce uint u0)

;; data maps

;; Land parcel registry
(define-map land-parcels uint {
    owner: principal,
    location: (string-ascii 256),
    size: uint,
    current-land-use: uint,
    zoning-restrictions: (string-ascii 512),
    registered-at: uint
})

;; Construction permits
(define-map construction-permits uint {
    parcel-id: uint,
    applicant: principal,
    permit-type: (string-ascii 128),
    description: (string-ascii 1024),
    proposed-land-use: uint,
    status: uint,
    submitted-at: uint,
    reviewed-at: (optional uint),
    reviewer: (optional principal),
    review-notes: (optional (string-ascii 512))
})

;; Land use change history
(define-map land-use-history uint {
    parcel-id: uint,
    previous-use: uint,
    new-use: uint,
    changed-at: uint,
    permit-id: uint
})

;; Authorized reviewers (government officials)
(define-map authorized-reviewers principal bool)

;; public functions

;; Initialize the contract owner as an authorized reviewer
(define-public (initialize)
    (begin
        (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
        (map-set authorized-reviewers CONTRACT_OWNER true)
        (ok true)
    )
)

;; Register a new land parcel
(define-public (register-land-parcel (location (string-ascii 256)) (size uint) (land-use uint) (zoning (string-ascii 512)))
    (let ((parcel-id (+ (var-get parcel-id-nonce) u1)))
        (asserts! (<= land-use LAND_USE_MIXED) ERR_INVALID_STATUS)
        (map-set land-parcels parcel-id {
            owner: tx-sender,
            location: location,
            size: size,
            current-land-use: land-use,
            zoning-restrictions: zoning,
            registered-at: block-height
        })
        (var-set parcel-id-nonce parcel-id)
        (ok parcel-id)
    )
)

;; Submit a construction permit application
(define-public (submit-permit-application (parcel-id uint) (permit-type (string-ascii 128)) (description (string-ascii 1024)) (proposed-land-use uint))
    (let ((permit-id (+ (var-get permit-id-nonce) u1))
          (parcel (map-get? land-parcels parcel-id)))
        (asserts! (is-some parcel) ERR_NOT_FOUND)
        (asserts! (is-eq (get owner (unwrap-panic parcel)) tx-sender) ERR_UNAUTHORIZED)
        (asserts! (<= proposed-land-use LAND_USE_MIXED) ERR_INVALID_STATUS)
        (map-set construction-permits permit-id {
            parcel-id: parcel-id,
            applicant: tx-sender,
            permit-type: permit-type,
            description: description,
            proposed-land-use: proposed-land-use,
            status: STATUS_PENDING,
            submitted-at: block-height,
            reviewed-at: none,
            reviewer: none,
            review-notes: none
        })
        (var-set permit-id-nonce permit-id)
        (ok permit-id)
    )
)

;; Review a permit application (only authorized reviewers)
(define-public (review-permit (permit-id uint) (approved bool) (notes (string-ascii 512)))
    (let ((permit (map-get? construction-permits permit-id)))
        (asserts! (is-some permit) ERR_NOT_FOUND)
        (asserts! (default-to false (map-get? authorized-reviewers tx-sender)) ERR_UNAUTHORIZED)
        (asserts! (is-eq (get status (unwrap-panic permit)) STATUS_PENDING) ERR_INVALID_STATUS)

        (let ((new-status (if approved STATUS_APPROVED STATUS_REJECTED))
              (permit-data (unwrap-panic permit)))
            (map-set construction-permits permit-id (merge permit-data {
                status: new-status,
                reviewed-at: (some block-height),
                reviewer: (some tx-sender),
                review-notes: (some notes)
            }))

            ;; If approved, update land use and record history
            (if approved
                (let ((parcel-id (get parcel-id permit-data))
                      (parcel (unwrap-panic (map-get? land-parcels parcel-id)))
                      (history-id (+ (var-get permit-id-nonce) u1)))
                    (map-set land-use-history history-id {
                        parcel-id: parcel-id,
                        previous-use: (get current-land-use parcel),
                        new-use: (get proposed-land-use permit-data),
                        changed-at: block-height,
                        permit-id: permit-id
                    })
                    (map-set land-parcels parcel-id (merge parcel {
                        current-land-use: (get proposed-land-use permit-data)
                    }))
                    (ok true)
                )
                (ok true)
            )
        )
    )
)

;; Add an authorized reviewer (only contract owner)
(define-public (add-authorized-reviewer (reviewer principal))
    (begin
        (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
        (map-set authorized-reviewers reviewer true)
        (ok true)
    )
)

;; Remove an authorized reviewer (only contract owner)
(define-public (remove-authorized-reviewer (reviewer principal))
    (begin
        (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
        (asserts! (not (is-eq reviewer CONTRACT_OWNER)) ERR_UNAUTHORIZED)
        (map-set authorized-reviewers reviewer false)
        (ok true)
    )
)

;; Transfer land ownership
(define-public (transfer-land-ownership (parcel-id uint) (new-owner principal))
    (let ((parcel (map-get? land-parcels parcel-id)))
        (asserts! (is-some parcel) ERR_NOT_FOUND)
        (asserts! (is-eq (get owner (unwrap-panic parcel)) tx-sender) ERR_UNAUTHORIZED)
        (map-set land-parcels parcel-id (merge (unwrap-panic parcel) {
            owner: new-owner
        }))
        (ok true)
    )
)

;; read only functions

;; Get land parcel information
(define-read-only (get-land-parcel (parcel-id uint))
    (map-get? land-parcels parcel-id)
)

;; Get permit information
(define-read-only (get-permit (permit-id uint))
    (map-get? construction-permits permit-id)
)

;; Get land use history
(define-read-only (get-land-use-history (history-id uint))
    (map-get? land-use-history history-id)
)

;; Check if principal is authorized reviewer
(define-read-only (is-authorized-reviewer (reviewer principal))
    (default-to false (map-get? authorized-reviewers reviewer))
)

;; Get current permit ID nonce
(define-read-only (get-permit-id-nonce)
    (var-get permit-id-nonce)
)

;; Get current parcel ID nonce
(define-read-only (get-parcel-id-nonce)
    (var-get parcel-id-nonce)
)

;; Get land use type name
(define-read-only (get-land-use-name (land-use-type uint))
    (if (is-eq land-use-type LAND_USE_RESIDENTIAL)
        "Residential"
        (if (is-eq land-use-type LAND_USE_COMMERCIAL)
            "Commercial"
            (if (is-eq land-use-type LAND_USE_INDUSTRIAL)
                "Industrial"
                (if (is-eq land-use-type LAND_USE_AGRICULTURAL)
                    "Agricultural"
                    (if (is-eq land-use-type LAND_USE_MIXED)
                        "Mixed Use"
                        "Unknown"
                    )
                )
            )
        )
    )
)

;; Get permit status name
(define-read-only (get-permit-status-name (status uint))
    (if (is-eq status STATUS_PENDING)
        "Pending"
        (if (is-eq status STATUS_APPROVED)
            "Approved"
            (if (is-eq status STATUS_REJECTED)
                "Rejected"
                (if (is-eq status STATUS_REVOKED)
                    "Revoked"
                    "Unknown"
                )
            )
        )
    )
)

;; private functions
;;

