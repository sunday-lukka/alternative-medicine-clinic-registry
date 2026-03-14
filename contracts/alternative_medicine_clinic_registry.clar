;; title: alternative_medicine_clinic_registry
;; version: 1.0.0
;; summary: Smart contract for Alternative Medicine Clinic Registry

(define-constant ERR-NOT-FOUND u404)
(define-constant ERR-UNAUTHORIZED u401)
(define-constant ERR-ALREADY-EXISTS u409)
(define-constant ERR-INVALID-INPUT u400)

(define-constant CONTRACT-OWNER tx-sender)

(define-map clinics
  { clinic-id: uint }
  {
    name: (string-ascii 100),
    owner: principal,
    specialty: (string-ascii 50),
    address: (string-ascii 150),
    phone: (string-ascii 20),
    license-number: (string-ascii 50),
    verified: bool,
    created-at: uint,
    updated-at: uint
  }
)

(define-map clinic-practitioners
  { clinic-id: uint, practitioner: principal }
  { name: (string-ascii 100), credentials: (string-ascii 200) }
)

(define-data-var next-clinic-id uint u1)
(define-data-var total-verified-clinics uint u0)

(define-public (register-clinic
  (clinic-name (string-ascii 100))
  (specialty (string-ascii 50))
  (address (string-ascii 150))
  (phone (string-ascii 20))
  (license-number (string-ascii 50))
)
  (let ((clinic-id (var-get next-clinic-id)))
    (map-set clinics
      { clinic-id: clinic-id }
      {
        name: clinic-name,
        owner: tx-sender,
        specialty: specialty,
        address: address,
        phone: phone,
        license-number: license-number,
        verified: false,
        created-at: burn-block-height,
        updated-at: burn-block-height
      }
    )
    (var-set next-clinic-id (+ clinic-id u1))
    (ok clinic-id)
  )
)

(define-public (add-practitioner
  (clinic-id uint)
  (practitioner-address principal)
  (practitioner-name (string-ascii 100))
  (credentials (string-ascii 200))
)
  (match (map-get? clinics { clinic-id: clinic-id })
    clinic (if (is-eq (get owner clinic) tx-sender)
      (begin
        (map-set clinic-practitioners
          { clinic-id: clinic-id, practitioner: practitioner-address }
          { name: practitioner-name, credentials: credentials }
        )
        (ok true)
      )
      (err ERR-UNAUTHORIZED)
    )
    (err ERR-NOT-FOUND)
  )
)

(define-public (verify-clinic (clinic-id uint))
  (if (is-eq tx-sender CONTRACT-OWNER)
    (match (map-get? clinics { clinic-id: clinic-id })
      clinic (begin
        (map-set clinics
          { clinic-id: clinic-id }
          (merge clinic { verified: true, updated-at: burn-block-height })
        )
        (var-set total-verified-clinics (+ (var-get total-verified-clinics) u1))
        (ok true)
      )
      (err ERR-NOT-FOUND)
    )
    (err ERR-UNAUTHORIZED)
  )
)

(define-public (update-clinic-info
  (clinic-id uint)
  (new-phone (string-ascii 20))
  (new-address (string-ascii 150))
)
  (match (map-get? clinics { clinic-id: clinic-id })
    clinic (if (is-eq (get owner clinic) tx-sender)
      (begin
        (map-set clinics
          { clinic-id: clinic-id }
          (merge clinic { phone: new-phone, address: new-address, updated-at: burn-block-height })
        )
        (ok true)
      )
      (err ERR-UNAUTHORIZED)
    )
    (err ERR-NOT-FOUND)
  )
)

(define-read-only (get-clinic-info (clinic-id uint))
  (map-get? clinics { clinic-id: clinic-id })
)

(define-read-only (get-practitioner (clinic-id uint) (practitioner-address principal))
  (map-get? clinic-practitioners { clinic-id: clinic-id, practitioner: practitioner-address })
)

(define-read-only (get-verified-clinics-count)
  (ok (var-get total-verified-clinics))
)
