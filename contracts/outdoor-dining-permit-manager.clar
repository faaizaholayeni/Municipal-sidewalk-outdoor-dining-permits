;; title: outdoor-dining-permit-manager
;; version: 1.0.0
;; summary: Restaurant licensing platform for outdoor seating permit management
;; description: Manages outdoor dining applications, inspections, accessibility compliance, and permit issuance

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-APPLICATION-NOT-FOUND (err u101))
(define-constant ERR-PERMIT-NOT-FOUND (err u102))
(define-constant ERR-INVALID-STATUS (err u103))
(define-constant ERR-ALREADY-EXISTS (err u104))
(define-constant ERR-INSUFFICIENT-CLEARANCE (err u105))
(define-constant ERR-INSPECTION-NOT-FOUND (err u106))
(define-constant ERR-VIOLATION-NOT-FOUND (err u107))

;; Application Status
(define-constant STATUS-PENDING u1)
(define-constant STATUS-UNDER-REVIEW u2)
(define-constant STATUS-INSPECTION-SCHEDULED u3)
(define-constant STATUS-APPROVED u4)
(define-constant STATUS-DENIED u5)
(define-constant STATUS-WITHDRAWN u6)

;; Permit Status
(define-constant PERMIT-ACTIVE u1)
(define-constant PERMIT-EXPIRED u2)
(define-constant PERMIT-SUSPENDED u3)
(define-constant PERMIT-REVOKED u4)

;; Inspection Status
(define-constant INSPECTION-SCHEDULED u1)
(define-constant INSPECTION-PASSED u2)
(define-constant INSPECTION-FAILED u3)

;; Minimum sidewalk clearance (in inches)
(define-constant MIN-CLEARANCE u48)

;; Data Variables
(define-data-var application-id-nonce uint u0)
(define-data-var permit-id-nonce uint u0)
(define-data-var inspection-id-nonce uint u0)
(define-data-var violation-id-nonce uint u0)

;; Data Maps

;; Permit Applications
(define-map permit-applications
  uint
  {
    restaurant-name: (string-ascii 100),
    owner: principal,
    address: (string-ascii 200),
    seating-capacity: uint,
    sidewalk-width: uint,
    clearance-width: uint,
    seating-dimensions: (string-ascii 200),
    application-date: uint,
    status: uint,
    application-fee-paid: bool
  }
)

;; Inspection Records
(define-map inspection-records
  uint
  {
    application-id: uint,
    inspector: principal,
    scheduled-date: uint,
    completed-date: uint,
    inspection-status: uint,
    clearance-measured: uint,
    ada-compliant: bool,
    safety-compliant: bool,
    inspector-notes: (string-ascii 500),
    pass: bool
  }
)

;; Active Permits
(define-map active-permits
  uint
  {
    application-id: uint,
    restaurant-name: (string-ascii 100),
    owner: principal,
    issue-date: uint,
    expiration-date: uint,
    seating-capacity: uint,
    permit-status: uint,
    conditions: (string-ascii 500)
  }
)

;; Violation Records
(define-map violation-records
  uint
  {
    permit-id: uint,
    violation-type: (string-ascii 100),
    description: (string-ascii 500),
    violation-date: uint,
    corrective-deadline: uint,
    corrected: bool,
    verified-by: (optional principal)
  }
)

;; Authorized Inspectors
(define-map authorized-inspectors principal bool)

;; Application to Permit Mapping
(define-map application-permit-map uint uint)

;; Permit to Application Mapping
(define-map permit-application-map uint uint)

;; Public Functions

;; Initialize contract owner as administrator
(map-set authorized-inspectors CONTRACT-OWNER true)

;; Submit Permit Application
(define-public (submit-permit-application
    (restaurant-name (string-ascii 100))
    (address (string-ascii 200))
    (seating-capacity uint)
    (sidewalk-width uint)
    (clearance-width uint)
    (seating-dimensions (string-ascii 200)))
  (let
    (
      (new-application-id (+ (var-get application-id-nonce) u1))
    )
    (asserts! (>= clearance-width MIN-CLEARANCE) ERR-INSUFFICIENT-CLEARANCE)
    (map-set permit-applications new-application-id
      {
        restaurant-name: restaurant-name,
        owner: tx-sender,
        address: address,
        seating-capacity: seating-capacity,
        sidewalk-width: sidewalk-width,
        clearance-width: clearance-width,
        seating-dimensions: seating-dimensions,
        application-date: block-height,
        status: STATUS-PENDING,
        application-fee-paid: false
      }
    )
    (var-set application-id-nonce new-application-id)
    (ok new-application-id)
  )
)

;; Update Application Status
(define-public (update-application-status (application-id uint) (new-status uint))
  (let
    (
      (application (unwrap! (map-get? permit-applications application-id) ERR-APPLICATION-NOT-FOUND))
    )
    (asserts! (is-authorized-inspector tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (is-valid-application-status new-status) ERR-INVALID-STATUS)
    (map-set permit-applications application-id
      (merge application { status: new-status })
    )
    (ok true)
  )
)

;; Schedule Inspection
(define-public (schedule-inspection
    (application-id uint)
    (scheduled-date uint))
  (let
    (
      (application (unwrap! (map-get? permit-applications application-id) ERR-APPLICATION-NOT-FOUND))
      (new-inspection-id (+ (var-get inspection-id-nonce) u1))
    )
    (asserts! (is-authorized-inspector tx-sender) ERR-NOT-AUTHORIZED)
    (map-set inspection-records new-inspection-id
      {
        application-id: application-id,
        inspector: tx-sender,
        scheduled-date: scheduled-date,
        completed-date: u0,
        inspection-status: INSPECTION-SCHEDULED,
        clearance-measured: u0,
        ada-compliant: false,
        safety-compliant: false,
        inspector-notes: "",
        pass: false
      }
    )
    (map-set permit-applications application-id
      (merge application { status: STATUS-INSPECTION-SCHEDULED })
    )
    (var-set inspection-id-nonce new-inspection-id)
    (ok new-inspection-id)
  )
)

;; Record Inspection Results
(define-public (record-inspection-results
    (inspection-id uint)
    (clearance-measured uint)
    (ada-compliant bool)
    (safety-compliant bool)
    (inspector-notes (string-ascii 500)))
  (let
    (
      (inspection (unwrap! (map-get? inspection-records inspection-id) ERR-INSPECTION-NOT-FOUND))
      (pass-status (and ada-compliant (and safety-compliant (>= clearance-measured MIN-CLEARANCE))))
      (inspection-status (if pass-status INSPECTION-PASSED INSPECTION-FAILED))
    )
    (asserts! (is-authorized-inspector tx-sender) ERR-NOT-AUTHORIZED)
    (map-set inspection-records inspection-id
      (merge inspection {
        completed-date: block-height,
        inspection-status: inspection-status,
        clearance-measured: clearance-measured,
        ada-compliant: ada-compliant,
        safety-compliant: safety-compliant,
        inspector-notes: inspector-notes,
        pass: pass-status
      })
    )
    (ok pass-status)
  )
)

;; Issue Permit
(define-public (issue-permit
    (application-id uint)
    (expiration-date uint)
    (conditions (string-ascii 500)))
  (let
    (
      (application (unwrap! (map-get? permit-applications application-id) ERR-APPLICATION-NOT-FOUND))
      (new-permit-id (+ (var-get permit-id-nonce) u1))
    )
    (asserts! (is-authorized-inspector tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (is-eq (get status application) STATUS-APPROVED) ERR-INVALID-STATUS)
    (map-set active-permits new-permit-id
      {
        application-id: application-id,
        restaurant-name: (get restaurant-name application),
        owner: (get owner application),
        issue-date: block-height,
        expiration-date: expiration-date,
        seating-capacity: (get seating-capacity application),
        permit-status: PERMIT-ACTIVE,
        conditions: conditions
      }
    )
    (map-set application-permit-map application-id new-permit-id)
    (map-set permit-application-map new-permit-id application-id)
    (var-set permit-id-nonce new-permit-id)
    (ok new-permit-id)
  )
)

;; Renew Permit
(define-public (renew-permit
    (permit-id uint)
    (new-expiration-date uint))
  (let
    (
      (permit (unwrap! (map-get? active-permits permit-id) ERR-PERMIT-NOT-FOUND))
    )
    (asserts! (is-authorized-inspector tx-sender) ERR-NOT-AUTHORIZED)
    (map-set active-permits permit-id
      (merge permit { expiration-date: new-expiration-date, permit-status: PERMIT-ACTIVE })
    )
    (ok true)
  )
)

;; Revoke Permit
(define-public (revoke-permit (permit-id uint))
  (let
    (
      (permit (unwrap! (map-get? active-permits permit-id) ERR-PERMIT-NOT-FOUND))
    )
    (asserts! (is-authorized-inspector tx-sender) ERR-NOT-AUTHORIZED)
    (map-set active-permits permit-id
      (merge permit { permit-status: PERMIT-REVOKED })
    )
    (ok true)
  )
)

;; Record Violation
(define-public (record-violation
    (permit-id uint)
    (violation-type (string-ascii 100))
    (description (string-ascii 500))
    (corrective-deadline uint))
  (let
    (
      (permit (unwrap! (map-get? active-permits permit-id) ERR-PERMIT-NOT-FOUND))
      (new-violation-id (+ (var-get violation-id-nonce) u1))
    )
    (asserts! (is-authorized-inspector tx-sender) ERR-NOT-AUTHORIZED)
    (map-set violation-records new-violation-id
      {
        permit-id: permit-id,
        violation-type: violation-type,
        description: description,
        violation-date: block-height,
        corrective-deadline: corrective-deadline,
        corrected: false,
        verified-by: none
      }
    )
    (var-set violation-id-nonce new-violation-id)
    (ok new-violation-id)
  )
)

;; Verify Corrective Action
(define-public (verify-corrective-action (violation-id uint))
  (let
    (
      (violation (unwrap! (map-get? violation-records violation-id) ERR-VIOLATION-NOT-FOUND))
    )
    (asserts! (is-authorized-inspector tx-sender) ERR-NOT-AUTHORIZED)
    (map-set violation-records violation-id
      (merge violation { corrected: true, verified-by: (some tx-sender) })
    )
    (ok true)
  )
)

;; Withdraw Application
(define-public (withdraw-application (application-id uint))
  (let
    (
      (application (unwrap! (map-get? permit-applications application-id) ERR-APPLICATION-NOT-FOUND))
    )
    (asserts! (is-eq tx-sender (get owner application)) ERR-NOT-AUTHORIZED)
    (map-set permit-applications application-id
      (merge application { status: STATUS-WITHDRAWN })
    )
    (ok true)
  )
)

;; Update Permit Status
(define-public (update-permit-status (permit-id uint) (new-status uint))
  (let
    (
      (permit (unwrap! (map-get? active-permits permit-id) ERR-PERMIT-NOT-FOUND))
    )
    (asserts! (is-authorized-inspector tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (is-valid-permit-status new-status) ERR-INVALID-STATUS)
    (map-set active-permits permit-id
      (merge permit { permit-status: new-status })
    )
    (ok true)
  )
)

;; Mark Application Fee as Paid
(define-public (mark-fee-paid (application-id uint))
  (let
    (
      (application (unwrap! (map-get? permit-applications application-id) ERR-APPLICATION-NOT-FOUND))
    )
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (map-set permit-applications application-id
      (merge application { application-fee-paid: true })
    )
    (ok true)
  )
)

;; Add Authorized Inspector
(define-public (add-inspector (inspector principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (ok (map-set authorized-inspectors inspector true))
  )
)

;; Remove Authorized Inspector
(define-public (remove-inspector (inspector principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (ok (map-delete authorized-inspectors inspector))
  )
)

;; Read-Only Functions

;; Get Application Details
(define-read-only (get-application (application-id uint))
  (ok (map-get? permit-applications application-id))
)

;; Get Inspection Details
(define-read-only (get-inspection (inspection-id uint))
  (ok (map-get? inspection-records inspection-id))
)

;; Get Permit Details
(define-read-only (get-permit (permit-id uint))
  (ok (map-get? active-permits permit-id))
)

;; Get Violation Details
(define-read-only (get-violation (violation-id uint))
  (ok (map-get? violation-records violation-id))
)

;; Get Permit by Application ID
(define-read-only (get-permit-by-application (application-id uint))
  (ok (map-get? application-permit-map application-id))
)

;; Check if Inspector is Authorized
(define-read-only (is-authorized-inspector (inspector principal))
  (default-to false (map-get? authorized-inspectors inspector))
)

;; Get Current Application ID
(define-read-only (get-current-application-id)
  (ok (var-get application-id-nonce))
)

;; Get Current Permit ID
(define-read-only (get-current-permit-id)
  (ok (var-get permit-id-nonce))
)

;; Get Current Inspection ID
(define-read-only (get-current-inspection-id)
  (ok (var-get inspection-id-nonce))
)

;; Get Minimum Clearance Requirement
(define-read-only (get-min-clearance)
  (ok MIN-CLEARANCE)
)

;; Private Functions

;; Validate Application Status
(define-private (is-valid-application-status (status uint))
  (or
    (is-eq status STATUS-PENDING)
    (or
      (is-eq status STATUS-UNDER-REVIEW)
      (or
        (is-eq status STATUS-INSPECTION-SCHEDULED)
        (or
          (is-eq status STATUS-APPROVED)
          (or
            (is-eq status STATUS-DENIED)
            (is-eq status STATUS-WITHDRAWN)
          )
        )
      )
    )
  )
)

;; Validate Permit Status
(define-private (is-valid-permit-status (status uint))
  (or
    (is-eq status PERMIT-ACTIVE)
    (or
      (is-eq status PERMIT-EXPIRED)
      (or
        (is-eq status PERMIT-SUSPENDED)
        (is-eq status PERMIT-REVOKED)
      )
    )
  )
)

