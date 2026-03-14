;; title: court_reporter_registry
;; version: 1.0.0
;; summary: Smart contract for Court Reporter Registry

(define-constant ERR-NOT-FOUND u404)
(define-constant ERR-UNAUTHORIZED u401)
(define-constant ERR-ALREADY-EXISTS u409)
(define-constant ERR-INVALID-INPUT u400)
(define-constant CONTRACT-OWNER tx-sender)

(define-map reporters
  { reporter-id: uint }
  {
    name: (string-ascii 100),
    license-number: (string-ascii 50),
    jurisdiction: (string-ascii 50),
    active: bool,
    registered-at: uint,
    certification-expiry: uint
  }
)

(define-map reporter-credentials
  { reporter-id: uint }
  {
    specialization: (string-ascii 100),
    languages: (string-ascii 200),
    experience-years: uint,
    verified: bool
  }
)

(define-data-var next-reporter-id uint u1)
(define-data-var total-reporters uint u0)

(define-public (register-reporter
  (name (string-ascii 100))
  (license-number (string-ascii 50))
  (jurisdiction (string-ascii 50))
  (expiry-blocks uint)
)
  (let ((reporter-id (var-get next-reporter-id)))
    (if (> (len name) u0)
      (begin
        (map-set reporters
          { reporter-id: reporter-id }
          {
            name: name,
            license-number: license-number,
            jurisdiction: jurisdiction,
            active: true,
            registered-at: burn-block-height,
            certification-expiry: (+ burn-block-height expiry-blocks)
          }
        )
        (var-set next-reporter-id (+ reporter-id u1))
        (var-set total-reporters (+ (var-get total-reporters) u1))
        (ok reporter-id)
      )
      (err ERR-INVALID-INPUT)
    )
  )
)

(define-public (add-credentials
  (reporter-id uint)
  (specialization (string-ascii 100))
  (languages (string-ascii 200))
  (experience-years uint)
)
  (match (map-get? reporters { reporter-id: reporter-id })
    reporter
    (begin
      (map-set reporter-credentials
        { reporter-id: reporter-id }
        {
          specialization: specialization,
          languages: languages,
          experience-years: experience-years,
          verified: false
        }
      )
      (ok true)
    )
    (err ERR-NOT-FOUND)
  )
)

(define-public (verify-reporter (reporter-id uint))
  (match (map-get? reporter-credentials { reporter-id: reporter-id })
    credentials
    (begin
      (map-set reporter-credentials
        { reporter-id: reporter-id }
        (merge credentials { verified: true })
      )
      (ok true)
    )
    (err ERR-NOT-FOUND)
  )
)

(define-public (deactivate-reporter (reporter-id uint))
  (match (map-get? reporters { reporter-id: reporter-id })
    reporter
    (begin
      (map-set reporters
        { reporter-id: reporter-id }
        (merge reporter { active: false })
      )
      (ok true)
    )
    (err ERR-NOT-FOUND)
  )
)

(define-read-only (get-reporter (reporter-id uint))
  (map-get? reporters { reporter-id: reporter-id })
)

(define-read-only (get-credentials (reporter-id uint))
  (map-get? reporter-credentials { reporter-id: reporter-id })
)

(define-read-only (get-total-reporters)
  (ok (var-get total-reporters))
)
