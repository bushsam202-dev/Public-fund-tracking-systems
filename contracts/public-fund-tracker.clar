(define-constant ERR_UNAUTHORIZED (err u401))
(define-constant ERR_INVALID_FUND (err u402))
(define-constant ERR_INSUFFICIENT_BALANCE (err u403))
(define-constant ERR_ALLOCATION_NOT_FOUND (err u404))
(define-constant ERR_EXPENDITURE_NOT_FOUND (err u405))
(define-constant ERR_INVALID_AMOUNT (err u406))
(define-constant ERR_FUND_FROZEN (err u407))
(define-constant ERR_ALREADY_EXISTS (err u408))

(define-constant CONTRACT_OWNER tx-sender)

(define-constant FUND_ACTIVE u0)
(define-constant FUND_FROZEN u1)
(define-constant FUND_CLOSED u2)

(define-constant ALLOCATION_PENDING u0)
(define-constant ALLOCATION_APPROVED u1)
(define-constant ALLOCATION_SPENT u2)
(define-constant ALLOCATION_CANCELLED u3)

(define-data-var fund-counter uint u0)
(define-data-var allocation-counter uint u0)
(define-data-var expenditure-counter uint u0)
(define-data-var total-public-funds uint u0)

(define-map public-funds
  { fund-id: uint }
  {
    name: (string-ascii 100),
    description: (string-ascii 500),
    total-budget: uint,
    allocated-amount: uint,
    spent-amount: uint,
    status: uint,
    created-at: uint,
    manager: principal,
    purpose: (string-ascii 200)
  }
)

(define-map fund-allocations
  { allocation-id: uint }
  {
    fund-id: uint,
    department: (string-ascii 100),
    purpose: (string-ascii 200),
    allocated-amount: uint,
    spent-amount: uint,
    status: uint,
    allocated-at: uint,
    allocated-by: principal
  }
)

(define-map expenditures
  { expenditure-id: uint }
  {
    allocation-id: uint,
    description: (string-ascii 300),
    amount: uint,
    recipient: principal,
    category: (string-ascii 100),
    spent-at: uint,
    approved-by: principal,
    receipt-hash: (optional (string-ascii 64))
  }
)

(define-map fund-managers
  { manager: principal }
  {
    name: (string-ascii 100),
    department: (string-ascii 100),
    authorized: bool,
    funds-managed: uint,
    total-allocated: uint
  }
)

(define-map budget-categories
  { category: (string-ascii 100) }
  {
    total-allocated: uint,
    total-spent: uint,
    active-allocations: uint
  }
)

(define-map audit-logs
  { log-id: uint }
  {
    fund-id: uint,
    action: (string-ascii 50),
    performed-by: principal,
    timestamp: uint,
    details: (string-ascii 200)
  }
)

(define-data-var audit-log-counter uint u0)

(define-public (create-public-fund
  (name (string-ascii 100))
  (description (string-ascii 500))
  (total-budget uint)
  (manager principal)
  (purpose (string-ascii 200)))
  (let
    (
      (fund-id (+ (var-get fund-counter) u1))
      (current-height burn-block-height)
    )
    (asserts! (> total-budget u0) ERR_INVALID_AMOUNT)
    
    (map-set public-funds
      { fund-id: fund-id }
      {
        name: name,
        description: description,
        total-budget: total-budget,
        allocated-amount: u0,
        spent-amount: u0,
        status: FUND_ACTIVE,
        created-at: current-height,
        manager: manager,
        purpose: purpose
      }
    )
    
    (var-set fund-counter fund-id)
    (var-set total-public-funds (+ (var-get total-public-funds) total-budget))
    (ok fund-id)
  )
)

(define-public (allocate-funds
  (fund-id uint)
  (department (string-ascii 100))
  (purpose (string-ascii 200))
  (amount uint))
  (let
    (
      (fund (unwrap! (map-get? public-funds { fund-id: fund-id }) ERR_INVALID_FUND))
      (allocation-id (+ (var-get allocation-counter) u1))
      (available-budget (- (get total-budget fund) (get allocated-amount fund)))
    )
    (asserts! (or (is-eq tx-sender CONTRACT_OWNER) (is-eq tx-sender (get manager fund))) ERR_UNAUTHORIZED)
    (asserts! (is-eq (get status fund) FUND_ACTIVE) ERR_FUND_FROZEN)
    (asserts! (>= available-budget amount) ERR_INSUFFICIENT_BALANCE)
    (asserts! (> amount u0) ERR_INVALID_AMOUNT)
    
    (map-set fund-allocations
      { allocation-id: allocation-id }
      {
        fund-id: fund-id,
        department: department,
        purpose: purpose,
        allocated-amount: amount,
        spent-amount: u0,
        status: ALLOCATION_APPROVED,
        allocated-at: burn-block-height,
        allocated-by: tx-sender
      }
    )
    
    (map-set public-funds
      { fund-id: fund-id }
      (merge fund { allocated-amount: (+ (get allocated-amount fund) amount) })
    )
    
    (var-set allocation-counter allocation-id)
    (ok allocation-id)
  )
)

(define-public (record-expenditure
  (allocation-id uint)
  (description (string-ascii 300))
  (amount uint)
  (recipient principal)
  (category (string-ascii 100))
  (receipt-hash (optional (string-ascii 64))))
  (let
    (
      (allocation (unwrap! (map-get? fund-allocations { allocation-id: allocation-id }) ERR_ALLOCATION_NOT_FOUND))
      (fund (unwrap! (map-get? public-funds { fund-id: (get fund-id allocation) }) ERR_INVALID_FUND))
      (expenditure-id (+ (var-get expenditure-counter) u1))
      (available-amount (- (get allocated-amount allocation) (get spent-amount allocation)))
    )
    (asserts! (or (is-eq tx-sender CONTRACT_OWNER) (is-eq tx-sender (get manager fund))) ERR_UNAUTHORIZED)
    (asserts! (>= available-amount amount) ERR_INSUFFICIENT_BALANCE)
    (asserts! (> amount u0) ERR_INVALID_AMOUNT)
    (asserts! (is-eq (get status allocation) ALLOCATION_APPROVED) ERR_ALLOCATION_NOT_FOUND)
    
    (map-set expenditures
      { expenditure-id: expenditure-id }
      {
        allocation-id: allocation-id,
        description: description,
        amount: amount,
        recipient: recipient,
        category: category,
        spent-at: burn-block-height,
        approved-by: tx-sender,
        receipt-hash: receipt-hash
      }
    )
    
    (map-set fund-allocations
      { allocation-id: allocation-id }
      (merge allocation { 
        spent-amount: (+ (get spent-amount allocation) amount),
        status: (if (is-eq (+ (get spent-amount allocation) amount) (get allocated-amount allocation))
                   ALLOCATION_SPENT
                   ALLOCATION_APPROVED)
      })
    )
    
    (map-set public-funds
      { fund-id: (get fund-id allocation) }
      (merge fund { spent-amount: (+ (get spent-amount fund) amount) })
    )
    
    (var-set expenditure-counter expenditure-id)
    (ok expenditure-id)
  )
)

(define-public (authorize-fund-manager
  (manager principal)
  (name (string-ascii 100))
  (department (string-ascii 100)))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    
    (map-set fund-managers
      { manager: manager }
      {
        name: name,
        department: department,
        authorized: true,
        funds-managed: u0,
        total-allocated: u0
      }
    )
    (ok true)
  )
)

(define-public (freeze-fund (fund-id uint))
  (let
    (
      (fund (unwrap! (map-get? public-funds { fund-id: fund-id }) ERR_INVALID_FUND))
    )
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    
    (map-set public-funds
      { fund-id: fund-id }
      (merge fund { status: FUND_FROZEN })
    )
    
    (ok true)
  )
)

(define-public (unfreeze-fund (fund-id uint))
  (let
    (
      (fund (unwrap! (map-get? public-funds { fund-id: fund-id }) ERR_INVALID_FUND))
    )
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (asserts! (is-eq (get status fund) FUND_FROZEN) ERR_FUND_FROZEN)
    
    (map-set public-funds
      { fund-id: fund-id }
      (merge fund { status: FUND_ACTIVE })
    )
    
    (ok true)
  )
)

(define-public (cancel-allocation (allocation-id uint))
  (let
    (
      (allocation (unwrap! (map-get? fund-allocations { allocation-id: allocation-id }) ERR_ALLOCATION_NOT_FOUND))
      (fund (unwrap! (map-get? public-funds { fund-id: (get fund-id allocation) }) ERR_INVALID_FUND))
    )
    (asserts! (or (is-eq tx-sender CONTRACT_OWNER) (is-eq tx-sender (get manager fund))) ERR_UNAUTHORIZED)
    (asserts! (is-eq (get spent-amount allocation) u0) ERR_ALLOCATION_NOT_FOUND)
    
    (map-set fund-allocations
      { allocation-id: allocation-id }
      (merge allocation { status: ALLOCATION_CANCELLED })
    )
    
    (map-set public-funds
      { fund-id: (get fund-id allocation) }
      (merge fund { allocated-amount: (- (get allocated-amount fund) (get allocated-amount allocation)) })
    )
    
    (ok true)
  )
)

(define-private (update-category-totals (category (string-ascii 100)) (amount uint))
  (let
    (
      (current-totals (default-to 
        { total-allocated: u0, total-spent: u0, active-allocations: u0 }
        (map-get? budget-categories { category: category })
      ))
    )
    (map-set budget-categories
      { category: category }
      (merge current-totals { total-spent: (+ (get total-spent current-totals) amount) })
    )
    (ok true)
  )
)

(define-private (log-audit-action (fund-id uint) (action (string-ascii 50)) (details (string-ascii 200)))
  (let
    (
      (log-id (+ (var-get audit-log-counter) u1))
    )
    (map-set audit-logs
      { log-id: log-id }
      {
        fund-id: fund-id,
        action: action,
        performed-by: tx-sender,
        timestamp: burn-block-height,
        details: details
      }
    )
    (var-set audit-log-counter log-id)
    (ok true)
  )
)

(define-private (uint-to-ascii (value uint))
  (if (is-eq value u0)
    "0"
    "amount")
)

(define-read-only (get-public-fund (fund-id uint))
  (map-get? public-funds { fund-id: fund-id })
)

(define-read-only (get-fund-allocation (allocation-id uint))
  (map-get? fund-allocations { allocation-id: allocation-id })
)

(define-read-only (get-expenditure (expenditure-id uint))
  (map-get? expenditures { expenditure-id: expenditure-id })
)

(define-read-only (get-fund-manager (manager principal))
  (map-get? fund-managers { manager: manager })
)

(define-read-only (get-budget-category (category (string-ascii 100)))
  (map-get? budget-categories { category: category })
)

(define-read-only (get-audit-log (log-id uint))
  (map-get? audit-logs { log-id: log-id })
)

(define-read-only (get-fund-count)
  (var-get fund-counter)
)

(define-read-only (get-allocation-count)
  (var-get allocation-counter)
)

(define-read-only (get-expenditure-count)
  (var-get expenditure-counter)
)

(define-read-only (get-total-public-funds)
  (var-get total-public-funds)
)

(define-read-only (get-fund-utilization (fund-id uint))
  (match (map-get? public-funds { fund-id: fund-id })
    fund (some {
      allocated-percentage: (/ (* (get allocated-amount fund) u100) (get total-budget fund)),
      spent-percentage: (/ (* (get spent-amount fund) u100) (get total-budget fund)),
      remaining-budget: (- (get total-budget fund) (get allocated-amount fund))
    })
    none
  )
)

(define-read-only (get-allocation-utilization (allocation-id uint))
  (match (map-get? fund-allocations { allocation-id: allocation-id })
    allocation (some {
      spent-percentage: (/ (* (get spent-amount allocation) u100) (get allocated-amount allocation)),
      remaining-amount: (- (get allocated-amount allocation) (get spent-amount allocation))
    })
    none
  )
)

