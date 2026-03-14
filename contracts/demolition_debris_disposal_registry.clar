;; title: demolition_debris_disposal_registry
;; version: 1.0.0
;; summary: Smart contract for Demolition Debris Disposal Registry

(define-constant ERR-NOT-FOUND u404)
(define-constant ERR-UNAUTHORIZED u403)
(define-constant ERR-INVALID-QUANTITY u400)
(define-constant ERR-ALREADY-REGISTERED u409)

(define-data-var next-site-id uint u0)
(define-data-var total-debris-tons uint u0)

(define-map demolition-sites
  { site-id: uint }
  {
    owner: principal,
    location: (string-ascii 100),
    debris-type: (string-ascii 50),
    quantity-tons: uint,
    registered-at: uint,
    completed: bool
  }
)

(define-map debris-disposal-records
  { record-id: uint }
  {
    site-id: uint,
    disposal-date: uint,
    facility-name: (string-ascii 100),
    final-destination: (string-ascii 100),
    disposed-quantity: uint,
    certified-by: principal
  }
)

(define-map site-ownership
  { owner: principal }
  { site-count: uint }
)

(define-public (register-demolition-site (location (string-ascii 100)) (debris-type (string-ascii 50)) (quantity-tons uint))
  (if (> quantity-tons u0)
    (let (
      (site-id (var-get next-site-id))
      )
      (map-set demolition-sites
        { site-id: site-id }
        {
          owner: tx-sender,
          location: location,
          debris-type: debris-type,
          quantity-tons: quantity-tons,
          registered-at: burn-block-height,
          completed: false
        }
      )
      (var-set next-site-id (+ site-id u1))
      (var-set total-debris-tons (+ (var-get total-debris-tons) quantity-tons))
      (ok site-id)
    )
    (err ERR-INVALID-QUANTITY)
  )
)

(define-public (record-disposal (site-id uint) (facility-name (string-ascii 100)) (final-destination (string-ascii 100)) (disposed-quantity uint))
  (match (map-get? demolition-sites { site-id: site-id })
    site (if (is-eq (get owner site) tx-sender)
      (let (
        (record-id (+ site-id burn-block-height))
        )
        (map-set debris-disposal-records
          { record-id: record-id }
          {
            site-id: site-id,
            disposal-date: burn-block-height,
            facility-name: facility-name,
            final-destination: final-destination,
            disposed-quantity: disposed-quantity,
            certified-by: tx-sender
          }
        )
        (ok record-id)
      )
      (err ERR-UNAUTHORIZED)
    )
    (err ERR-NOT-FOUND)
  )
)

(define-public (mark-site-completed (site-id uint))
  (match (map-get? demolition-sites { site-id: site-id })
    site (if (is-eq (get owner site) tx-sender)
      (begin
        (map-set demolition-sites
          { site-id: site-id }
          (merge site { completed: true })
        )
        (ok true)
      )
      (err ERR-UNAUTHORIZED)
    )
    (err ERR-NOT-FOUND)
  )
)

(define-read-only (get-site-details (site-id uint))
  (match (map-get? demolition-sites { site-id: site-id })
    site (ok site)
    (err ERR-NOT-FOUND)
  )
)

(define-read-only (get-disposal-record (record-id uint))
  (match (map-get? debris-disposal-records { record-id: record-id })
    record (ok record)
    (err ERR-NOT-FOUND)
  )
)

(define-read-only (get-total-debris-registered)
  (ok (var-get total-debris-tons))
)
