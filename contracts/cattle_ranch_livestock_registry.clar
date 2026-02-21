;; title: cattle_ranch_livestock_registry
;; version: 1.0.0
;; summary: Smart contract for Cattle Ranch Livestock Registry

(define-constant ERR-NOT-FOUND u404)
(define-constant ERR-UNAUTHORIZED u401)
(define-constant ERR-INVALID-ID u400)
(define-constant ERR-DUPLICATE-ID u409)
(define-constant ERR-INVALID-STATUS u422)

(define-data-var contract-owner principal tx-sender)
(define-data-var total-cattle uint u0)

(define-map cattle
  { cattle-id: uint }
  {
    owner: principal,
    breed: (string-ascii 30),
    age-years: uint,
    weight-kg: uint,
    health-status: (string-ascii 20),
    registered-at: uint,
    last-checkup: uint
  }
)

(define-map cattle-locations
  { cattle-id: uint }
  {
    pasture: (string-ascii 50),
    latitude: int,
    longitude: int,
    updated-at: uint
  }
)

(define-map owner-cattle
  { owner: principal }
  { cattle-list: (list 100 uint) }
)

(define-public (register-cattle
  (cattle-id uint)
  (breed (string-ascii 30))
  (age-years uint)
  (weight-kg uint))
  (let ((current-count (var-get total-cattle)))
    (asserts! (is-eq (var-get contract-owner) tx-sender) (err ERR-UNAUTHORIZED))
    (asserts! (is-none (map-get? cattle { cattle-id: cattle-id })) (err ERR-DUPLICATE-ID))
    (map-set cattle
      { cattle-id: cattle-id }
      {
        owner: tx-sender,
        breed: breed,
        age-years: age-years,
        weight-kg: weight-kg,
        health-status: "healthy",
        registered-at: burn-block-height,
        last-checkup: burn-block-height
      }
    )
    (var-set total-cattle (+ current-count u1))
    (ok cattle-id)
  )
)

(define-public (update-health-status
  (cattle-id uint)
  (new-status (string-ascii 20)))
  (let ((cattle-record (map-get? cattle { cattle-id: cattle-id })))
    (asserts! (is-some cattle-record) (err ERR-NOT-FOUND))
    (asserts! (is-eq (var-get contract-owner) tx-sender) (err ERR-UNAUTHORIZED))
    (let ((current (unwrap! cattle-record (err ERR-NOT-FOUND))))
      (map-set cattle
        { cattle-id: cattle-id }
        {
          owner: (get owner current),
          breed: (get breed current),
          age-years: (get age-years current),
          weight-kg: (get weight-kg current),
          health-status: new-status,
          registered-at: (get registered-at current),
          last-checkup: burn-block-height
        }
      )
      (ok true)
    )
  )
)

(define-public (update-location
  (cattle-id uint)
  (pasture (string-ascii 50))
  (latitude int)
  (longitude int))
  (let ((cattle-check (map-get? cattle { cattle-id: cattle-id })))
    (asserts! (is-some cattle-check) (err ERR-NOT-FOUND))
    (asserts! (is-eq (var-get contract-owner) tx-sender) (err ERR-UNAUTHORIZED))
    (map-set cattle-locations
      { cattle-id: cattle-id }
      {
        pasture: pasture,
        latitude: latitude,
        longitude: longitude,
        updated-at: burn-block-height
      }
    )
    (ok true)
  )
)

(define-public (transfer-cattle
  (cattle-id uint)
  (new-owner principal))
  (let ((cattle-record (map-get? cattle { cattle-id: cattle-id })))
    (asserts! (is-some cattle-record) (err ERR-NOT-FOUND))
    (asserts! (is-eq (var-get contract-owner) tx-sender) (err ERR-UNAUTHORIZED))
    (let ((current (unwrap! cattle-record (err ERR-NOT-FOUND))))
      (map-set cattle
        { cattle-id: cattle-id }
        {
          owner: new-owner,
          breed: (get breed current),
          age-years: (get age-years current),
          weight-kg: (get weight-kg current),
          health-status: (get health-status current),
          registered-at: (get registered-at current),
          last-checkup: (get last-checkup current)
        }
      )
      (ok true)
    )
  )
)

(define-read-only (get-cattle-info (cattle-id uint))
  (map-get? cattle { cattle-id: cattle-id })
)

(define-read-only (get-cattle-location (cattle-id uint))
  (map-get? cattle-locations { cattle-id: cattle-id })
)

(define-read-only (get-total-cattle)
  (ok (var-get total-cattle))
)
