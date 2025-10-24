;; Expenditure Documentation System Contract
;; Creates immutable records of all school expenditures with receipt verification,
;; vendor payment confirmation, and program impact attribution.

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-not-found (err u201))
(define-constant err-unauthorized (err u202))
(define-constant err-invalid-amount (err u203))
(define-constant err-already-approved (err u204))
(define-constant err-already-rejected (err u205))
(define-constant err-vendor-not-qualified (err u206))
(define-constant err-pending-approval (err u207))

;; Data Variables
(define-data-var expenditure-counter uint u0)
(define-data-var vendor-counter uint u0)
(define-data-var approval-counter uint u0)
(define-data-var total-expenditures uint u0)

;; Data Maps
(define-map expenditures
  { expenditure-id: uint }
  {
    program-id: uint,
    vendor-id: uint,
    amount: uint,
    category: (string-ascii 100),
    description: (string-ascii 300),
    receipt-hash: (string-ascii 64),
    submitted-by: principal,
    approved: bool,
    rejected: bool,
    payment-confirmed: bool,
    timestamp: uint,
    approval-date: uint
  }
)

(define-map vendors
  { vendor-id: uint }
  {
    name: (string-ascii 100),
    address: (string-ascii 200),
    qualified: bool,
    total-payments: uint,
    transaction-count: uint,
    registered-by: principal,
    registration-date: uint
  }
)

(define-map purchase-approvals
  { approval-id: uint }
  {
    expenditure-id: uint,
    approver: principal,
    approved: bool,
    notes: (string-ascii 300),
    timestamp: uint
  }
)

(define-map vendor-qualifications
  { vendor-id: uint, requirement-id: uint }
  {
    requirement-name: (string-ascii 100),
    met: bool,
    verification-date: uint,
    verified-by: principal
  }
)

(define-map budget-variances
  { program-id: uint, period: uint }
  {
    budgeted-amount: uint,
    actual-amount: uint,
    variance: int,
    variance-percentage: int,
    notes: (string-ascii 300)
  }
)

(define-map compliance-checks
  { expenditure-id: uint }
  {
    compliant: bool,
    check-date: uint,
    checked-by: principal,
    violations: (string-ascii 500),
    severity: uint
  }
)

;; Private Functions
(define-private (is-contract-owner)
  (is-eq tx-sender contract-owner)
)

;; Public Functions

;; Register a new vendor
(define-public (register-vendor (name (string-ascii 100)) (address (string-ascii 200)))
  (let
    (
      (new-vendor-id (+ (var-get vendor-counter) u1))
    )
    (asserts! (is-contract-owner) err-owner-only)
    
    (map-set vendors
      { vendor-id: new-vendor-id }
      {
        name: name,
        address: address,
        qualified: false,
        total-payments: u0,
        transaction-count: u0,
        registered-by: tx-sender,
        registration-date: stacks-block-height
      }
    )
    
    (var-set vendor-counter new-vendor-id)
    (ok new-vendor-id)
  )
)

;; Qualify a vendor
(define-public (qualify-vendor (vendor-id uint))
  (let
    (
      (vendor (unwrap! (map-get? vendors { vendor-id: vendor-id }) err-not-found))
    )
    (asserts! (is-contract-owner) err-owner-only)
    
    (map-set vendors
      { vendor-id: vendor-id }
      (merge vendor { qualified: true })
    )
    
    (ok true)
  )
)

;; Submit an expenditure record
(define-public (submit-expenditure 
    (program-id uint) 
    (vendor-id uint) 
    (amount uint) 
    (category (string-ascii 100))
    (description (string-ascii 300))
    (receipt-hash (string-ascii 64)))
  (let
    (
      (new-expenditure-id (+ (var-get expenditure-counter) u1))
      (vendor (unwrap! (map-get? vendors { vendor-id: vendor-id }) err-not-found))
    )
    (asserts! (get qualified vendor) err-vendor-not-qualified)
    (asserts! (> amount u0) err-invalid-amount)
    
    (map-set expenditures
      { expenditure-id: new-expenditure-id }
      {
        program-id: program-id,
        vendor-id: vendor-id,
        amount: amount,
        category: category,
        description: description,
        receipt-hash: receipt-hash,
        submitted-by: tx-sender,
        approved: false,
        rejected: false,
        payment-confirmed: false,
        timestamp: stacks-block-height,
        approval-date: u0
      }
    )
    
    (var-set expenditure-counter new-expenditure-id)
    (ok new-expenditure-id)
  )
)

;; Approve an expenditure
(define-public (approve-expenditure (expenditure-id uint) (notes (string-ascii 300)))
  (let
    (
      (expenditure (unwrap! (map-get? expenditures { expenditure-id: expenditure-id }) err-not-found))
      (new-approval-id (+ (var-get approval-counter) u1))
    )
    (asserts! (is-contract-owner) err-owner-only)
    (asserts! (not (get approved expenditure)) err-already-approved)
    (asserts! (not (get rejected expenditure)) err-already-rejected)
    
    (map-set expenditures
      { expenditure-id: expenditure-id }
      (merge expenditure {
        approved: true,
        approval-date: stacks-block-height
      })
    )
    
    (map-set purchase-approvals
      { approval-id: new-approval-id }
      {
        expenditure-id: expenditure-id,
        approver: tx-sender,
        approved: true,
        notes: notes,
        timestamp: stacks-block-height
      }
    )
    
    (var-set approval-counter new-approval-id)
    (ok true)
  )
)

;; Reject an expenditure
(define-public (reject-expenditure (expenditure-id uint) (notes (string-ascii 300)))
  (let
    (
      (expenditure (unwrap! (map-get? expenditures { expenditure-id: expenditure-id }) err-not-found))
      (new-approval-id (+ (var-get approval-counter) u1))
    )
    (asserts! (is-contract-owner) err-owner-only)
    (asserts! (not (get approved expenditure)) err-already-approved)
    (asserts! (not (get rejected expenditure)) err-already-rejected)
    
    (map-set expenditures
      { expenditure-id: expenditure-id }
      (merge expenditure { rejected: true })
    )
    
    (map-set purchase-approvals
      { approval-id: new-approval-id }
      {
        expenditure-id: expenditure-id,
        approver: tx-sender,
        approved: false,
        notes: notes,
        timestamp: stacks-block-height
      }
    )
    
    (var-set approval-counter new-approval-id)
    (ok true)
  )
)

;; Confirm payment to vendor
(define-public (confirm-payment (expenditure-id uint))
  (let
    (
      (expenditure (unwrap! (map-get? expenditures { expenditure-id: expenditure-id }) err-not-found))
      (vendor (unwrap! (map-get? vendors { vendor-id: (get vendor-id expenditure) }) err-not-found))
    )
    (asserts! (is-contract-owner) err-owner-only)
    (asserts! (get approved expenditure) err-pending-approval)
    
    (map-set expenditures
      { expenditure-id: expenditure-id }
      (merge expenditure { payment-confirmed: true })
    )
    
    (map-set vendors
      { vendor-id: (get vendor-id expenditure) }
      (merge vendor {
        total-payments: (+ (get total-payments vendor) (get amount expenditure)),
        transaction-count: (+ (get transaction-count vendor) u1)
      })
    )
    
    (var-set total-expenditures (+ (var-get total-expenditures) (get amount expenditure)))
    (ok true)
  )
)

;; Record compliance check
(define-public (record-compliance-check 
    (expenditure-id uint) 
    (compliant bool) 
    (violations (string-ascii 500))
    (severity uint))
  (let
    (
      (expenditure (unwrap! (map-get? expenditures { expenditure-id: expenditure-id }) err-not-found))
    )
    (asserts! (is-contract-owner) err-owner-only)
    
    (map-set compliance-checks
      { expenditure-id: expenditure-id }
      {
        compliant: compliant,
        check-date: stacks-block-height,
        checked-by: tx-sender,
        violations: violations,
        severity: severity
      }
    )
    
    (ok true)
  )
)

;; Record budget variance
(define-public (record-variance 
    (program-id uint) 
    (period uint) 
    (budgeted-amount uint) 
    (actual-amount uint)
    (notes (string-ascii 300)))
  (let
    (
      (variance (if (>= actual-amount budgeted-amount)
                    (to-int (- actual-amount budgeted-amount))
                    (- (to-int (- budgeted-amount actual-amount)))))
      (variance-pct (if (> budgeted-amount u0)
                        (/ (* variance 100) (to-int budgeted-amount))
                        0))
    )
    (asserts! (is-contract-owner) err-owner-only)
    
    (map-set budget-variances
      { program-id: program-id, period: period }
      {
        budgeted-amount: budgeted-amount,
        actual-amount: actual-amount,
        variance: variance,
        variance-percentage: variance-pct,
        notes: notes
      }
    )
    
    (ok true)
  )
)

;; Read-only Functions

;; Get expenditure details
(define-read-only (get-expenditure (expenditure-id uint))
  (map-get? expenditures { expenditure-id: expenditure-id })
)

;; Get vendor details
(define-read-only (get-vendor (vendor-id uint))
  (map-get? vendors { vendor-id: vendor-id })
)

;; Get approval details
(define-read-only (get-approval (approval-id uint))
  (map-get? purchase-approvals { approval-id: approval-id })
)

;; Get compliance check
(define-read-only (get-compliance-check (expenditure-id uint))
  (map-get? compliance-checks { expenditure-id: expenditure-id })
)

;; Get budget variance
(define-read-only (get-budget-variance (program-id uint) (period uint))
  (map-get? budget-variances { program-id: program-id, period: period })
)

;; Get total expenditure count
(define-read-only (get-total-expenditures-count)
  (ok (var-get expenditure-counter))
)

;; Get total vendor count
(define-read-only (get-total-vendors-count)
  (ok (var-get vendor-counter))
)

;; Get total confirmed expenditure amount
(define-read-only (get-total-expenditure-amount)
  (ok (var-get total-expenditures))
)

;; Get vendor payment total
(define-read-only (get-vendor-payment-total (vendor-id uint))
  (let
    (
      (vendor (unwrap! (map-get? vendors { vendor-id: vendor-id }) err-not-found))
    )
    (ok (get total-payments vendor))
  )
)

;; Check if vendor is qualified
(define-read-only (is-vendor-qualified (vendor-id uint))
  (let
    (
      (vendor (unwrap! (map-get? vendors { vendor-id: vendor-id }) err-not-found))
    )
    (ok (get qualified vendor))
  )
)

;; title: expenditure-documentation-system
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;

