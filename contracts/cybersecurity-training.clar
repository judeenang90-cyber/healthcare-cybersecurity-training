(define-constant ERR_UNAUTHORIZED (err u100))
(define-constant ERR_NOT_TRAINEE (err u101))
(define-constant ERR_INVALID_SEVERITY (err u102))

(define-data-var admin principal tx-sender)
(define-data-var next-incident-id uint u1)

(define-map trainees principal bool)

(define-map module-completions
  {
    trainee: principal,
    module-id: (string-ascii 32)
  }
  bool)

(define-map incidents
  uint
  {
    reporter: principal,
    description: (string-utf8 256),
    severity: uint,
    status: (string-ascii 16),
    created-at: uint
  })

(define-map certifications
  principal
  {
    issued-at: uint,
    valid-until: (optional uint)
  })

(define-read-only (get-admin)
  (ok (var-get admin)))

(define-read-only (is-trainee (who principal))
  (default-to false (map-get? trainees who)))

(define-read-only (get-module-completion (who principal) (module-id (string-ascii 32)))
  (default-to false (map-get? module-completions { trainee: who, module-id: module-id })))

(define-read-only (get-incident (id uint))
  (map-get? incidents id))

(define-read-only (get-certification (who principal))
  (map-get? certifications who))

(define-private (only-admin)
  (begin
    (if (is-eq tx-sender (var-get admin))
        (ok true)
        ERR_UNAUTHORIZED)))

(define-private (only-trainee (who principal))
  (if (default-to false (map-get? trainees who))
      (ok true)
      ERR_NOT_TRAINEE))

(define-public (set-admin (new-admin principal))
  (begin
    (try! (only-admin))
    (var-set admin new-admin)
    (ok true)))

(define-public (register-trainee (trainee principal))
  (begin
    (try! (only-admin))
    (map-set trainees trainee true)
    (ok true)))

(define-public (unregister-trainee (trainee principal))
  (begin
    (try! (only-admin))
    (map-delete trainees trainee)
    (ok true)))

(define-public (complete-module (module-id (string-ascii 32)))
  (begin
    (try! (only-trainee tx-sender))
    (map-set module-completions
      { trainee: tx-sender, module-id: module-id }
      true)
    (ok true)))

(define-public (report-incident
    (description (string-utf8 256))
    (severity uint))
  (begin
    (try! (only-trainee tx-sender))
    (if (or (< severity u1) (> severity u5))
        ERR_INVALID_SEVERITY
        (let
          (
            (id (var-get next-incident-id))
          )
          (begin
            (map-set incidents
              id
              {
                reporter: tx-sender,
                description: description,
                severity: severity,
                status: "open",
                created-at: id
              })
            (var-set next-incident-id (+ id u1))
            (ok id))))))

(define-public (update-incident-status
    (id uint)
    (new-status (string-ascii 16)))
  (begin
    (try! (only-admin))
    (match (map-get? incidents id)
      incident
        (begin
          (map-set incidents
            id
            {
              reporter: (get reporter incident),
              description: (get description incident),
              severity: (get severity incident),
              status: new-status,
              created-at: (get created-at incident)
            })
          (ok true))
      ERR_INVALID_SEVERITY)))

(define-public (issue-certification
    (trainee principal)
    (valid-until (optional uint)))
  (begin
    (try! (only-admin))
    (try! (only-trainee trainee))
    (map-set certifications
      trainee
      {
        issued-at: u0,
        valid-until: valid-until
      })
    (ok true)))

(define-public (revoke-certification (trainee principal))
  (begin
    (try! (only-admin))
    (map-delete certifications trainee)
    (ok true)))

