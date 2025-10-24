;; Educational Program Allocator Contract
;; Manages budget allocation across educational programs with spending limits,
;; milestone requirements, and impact measurement criteria.

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-invalid-amount (err u103))
(define-constant err-insufficient-budget (err u104))
(define-constant err-already-exists (err u105))
(define-constant err-program-inactive (err u106))
(define-constant err-milestone-not-met (err u107))

;; Data Variables
(define-data-var program-counter uint u0)
(define-data-var total-allocated-budget uint u0)
(define-data-var total-spent-budget uint u0)

;; Data Maps
(define-map programs
  { program-id: uint }
  {
    name: (string-ascii 100),
    allocated-budget: uint,
    spent-amount: uint,
    remaining-budget: uint,
    manager: principal,
    active: bool,
    created-at: uint,
    milestone-count: uint,
    student-count: uint,
    impact-score: uint
  }
)

(define-map program-milestones
  { program-id: uint, milestone-id: uint }
  {
    description: (string-ascii 200),
    target-amount: uint,
    achieved: bool,
    completion-date: uint
  }
)

(define-map community-inputs
  { program-id: uint, voter: principal }
  {
    support: bool,
    feedback: (string-ascii 500),
    timestamp: uint
  }
)

(define-map program-outcomes
  { program-id: uint, outcome-id: uint }
  {
    metric-name: (string-ascii 100),
    baseline-value: uint,
    current-value: uint,
    target-value: uint,
    measurement-date: uint
  }
)

(define-map budget-amendments
  { amendment-id: uint }
  {
    program-id: uint,
    old-budget: uint,
    new-budget: uint,
    reason: (string-ascii 300),
    approved: bool,
    requested-by: principal,
    timestamp: uint
  }
)

;; Private Functions
(define-private (is-contract-owner)
  (is-eq tx-sender contract-owner)
)

;; Public Functions

;; Create a new educational program with budget allocation
(define-public (create-program (name (string-ascii 100)) (allocated-budget uint) (manager principal))
  (let
    (
      (new-program-id (+ (var-get program-counter) u1))
    )
    (asserts! (is-contract-owner) err-owner-only)
    (asserts! (> allocated-budget u0) err-invalid-amount)
    
    (map-set programs
      { program-id: new-program-id }
      {
        name: name,
        allocated-budget: allocated-budget,
        spent-amount: u0,
        remaining-budget: allocated-budget,
        manager: manager,
        active: true,
        created-at: stacks-block-height,
        milestone-count: u0,
        student-count: u0,
        impact-score: u0
      }
    )
    
    (var-set program-counter new-program-id)
    (var-set total-allocated-budget (+ (var-get total-allocated-budget) allocated-budget))
    (ok new-program-id)
  )
)

;; Record spending for a program
(define-public (record-spending (program-id uint) (amount uint))
  (let
    (
      (program (unwrap! (map-get? programs { program-id: program-id }) err-not-found))
    )
    (asserts! (or (is-contract-owner) (is-eq tx-sender (get manager program))) err-unauthorized)
    (asserts! (get active program) err-program-inactive)
    (asserts! (<= amount (get remaining-budget program)) err-insufficient-budget)
    (asserts! (> amount u0) err-invalid-amount)
    
    (map-set programs
      { program-id: program-id }
      (merge program {
        spent-amount: (+ (get spent-amount program) amount),
        remaining-budget: (- (get remaining-budget program) amount)
      })
    )
    
    (var-set total-spent-budget (+ (var-get total-spent-budget) amount))
    (ok true)
  )
)

;; Add a milestone to a program
(define-public (add-milestone (program-id uint) (description (string-ascii 200)) (target-amount uint))
  (let
    (
      (program (unwrap! (map-get? programs { program-id: program-id }) err-not-found))
      (new-milestone-id (+ (get milestone-count program) u1))
    )
    (asserts! (or (is-contract-owner) (is-eq tx-sender (get manager program))) err-unauthorized)
    (asserts! (get active program) err-program-inactive)
    
    (map-set program-milestones
      { program-id: program-id, milestone-id: new-milestone-id }
      {
        description: description,
        target-amount: target-amount,
        achieved: false,
        completion-date: u0
      }
    )
    
    (map-set programs
      { program-id: program-id }
      (merge program { milestone-count: new-milestone-id })
    )
    
    (ok new-milestone-id)
  )
)

;; Mark milestone as achieved
(define-public (complete-milestone (program-id uint) (milestone-id uint))
  (let
    (
      (program (unwrap! (map-get? programs { program-id: program-id }) err-not-found))
      (milestone (unwrap! (map-get? program-milestones { program-id: program-id, milestone-id: milestone-id }) err-not-found))
    )
    (asserts! (or (is-contract-owner) (is-eq tx-sender (get manager program))) err-unauthorized)
    
    (map-set program-milestones
      { program-id: program-id, milestone-id: milestone-id }
      (merge milestone {
        achieved: true,
        completion-date: stacks-block-height
      })
    )
    
    (ok true)
  )
)

;; Submit community input for a program
(define-public (submit-community-input (program-id uint) (support bool) (feedback (string-ascii 500)))
  (let
    (
      (program (unwrap! (map-get? programs { program-id: program-id }) err-not-found))
    )
    (asserts! (get active program) err-program-inactive)
    
    (map-set community-inputs
      { program-id: program-id, voter: tx-sender }
      {
        support: support,
        feedback: feedback,
        timestamp: stacks-block-height
      }
    )
    
    (ok true)
  )
)

;; Update program impact score
(define-public (update-impact-score (program-id uint) (new-score uint))
  (let
    (
      (program (unwrap! (map-get? programs { program-id: program-id }) err-not-found))
    )
    (asserts! (or (is-contract-owner) (is-eq tx-sender (get manager program))) err-unauthorized)
    
    (map-set programs
      { program-id: program-id }
      (merge program { impact-score: new-score })
    )
    
    (ok true)
  )
)

;; Update student participation count
(define-public (update-student-count (program-id uint) (count uint))
  (let
    (
      (program (unwrap! (map-get? programs { program-id: program-id }) err-not-found))
    )
    (asserts! (or (is-contract-owner) (is-eq tx-sender (get manager program))) err-unauthorized)
    
    (map-set programs
      { program-id: program-id }
      (merge program { student-count: count })
    )
    
    (ok true)
  )
)

;; Deactivate a program
(define-public (deactivate-program (program-id uint))
  (let
    (
      (program (unwrap! (map-get? programs { program-id: program-id }) err-not-found))
    )
    (asserts! (is-contract-owner) err-owner-only)
    
    (map-set programs
      { program-id: program-id }
      (merge program { active: false })
    )
    
    (ok true)
  )
)

;; Read-only Functions

;; Get program details
(define-read-only (get-program (program-id uint))
  (map-get? programs { program-id: program-id })
)

;; Get milestone details
(define-read-only (get-milestone (program-id uint) (milestone-id uint))
  (map-get? program-milestones { program-id: program-id, milestone-id: milestone-id })
)

;; Get community input
(define-read-only (get-community-input (program-id uint) (voter principal))
  (map-get? community-inputs { program-id: program-id, voter: voter })
)

;; Get total programs
(define-read-only (get-total-programs)
  (ok (var-get program-counter))
)

;; Get total allocated budget
(define-read-only (get-total-allocated)
  (ok (var-get total-allocated-budget))
)

;; Get total spent budget
(define-read-only (get-total-spent)
  (ok (var-get total-spent-budget))
)

;; Calculate program efficiency (spent vs allocated ratio)
(define-read-only (get-program-efficiency (program-id uint))
  (let
    (
      (program (unwrap! (map-get? programs { program-id: program-id }) err-not-found))
    )
    (ok (/ (* (get spent-amount program) u100) (get allocated-budget program)))
  )
)

;; Get remaining budget across all programs
(define-read-only (get-total-remaining-budget)
  (ok (- (var-get total-allocated-budget) (var-get total-spent-budget)))
)

;; title: educational-program-allocator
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

