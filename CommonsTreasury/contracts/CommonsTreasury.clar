;; CommonsTreasury - Democratic Funding Protocol for Shared Resources
;; A quadratic allocation system that empowers collective decision-making on Stacks

;; Constants
(define-constant treasury-steward tx-sender)
(define-constant err-steward-only (err u100))
(define-constant err-entry-not-found (err u101))
(define-constant err-entry-duplicate (err u102))
(define-constant err-invalid-input (err u103))
(define-constant err-window-inactive (err u104))
(define-constant err-window-closed (err u105))
(define-constant err-stake-exists (err u106))
(define-constant err-unauthorized-action (err u107))

;; Data Variables
(define-data-var window-counter uint u0)
(define-data-var treasury-commission-bps uint u200) ;; 2% (in basis points)

;; Data Maps
(define-map allocation-windows
  uint
  {
    window-title: (string-ascii 50),
    window-description: (string-ascii 500),
    coordinator: principal,
    matching-treasury: uint,
    stake-aggregate: uint,
    opening-block: uint,
    closing-block: uint,
    stakes-active: bool,
    completed: bool
  }
)

(define-map proposals
  { window-id: uint, proposal-id: uint }
  {
    proposer: principal,
    proposal-title: (string-ascii 50),
    proposal-description: (string-ascii 500),
    stakes-received: uint,
    stakeholder-count: uint,
    open: bool
  }
)

(define-map proposal-counter
  uint
  uint
)

(define-map stake-records
  { window-id: uint, proposal-id: uint, stakeholder: principal }
  {
    stake-size: uint,
    stake-block: uint
  }
)

(define-map proposal-stakeholders
  { window-id: uint, proposal-id: uint }
  (list 1000 principal)
)

;; Read-only functions
(define-read-only (get-allocation-window (window-id uint))
  (map-get? allocation-windows window-id)
)

(define-read-only (get-proposal (window-id uint) (proposal-id uint))
  (map-get? proposals { window-id: window-id, proposal-id: proposal-id })
)

(define-read-only (get-stake (window-id uint) (proposal-id uint) (stakeholder principal))
  (map-get? stake-records { window-id: window-id, proposal-id: proposal-id, stakeholder: stakeholder })
)

(define-read-only (get-window-counter)
  (var-get window-counter)
)

(define-read-only (get-proposal-count (window-id uint))
  (default-to u0 (map-get? proposal-counter window-id))
)

;; Helper function for square root using lookup table approach
;; This calculates sqrt for common stakeholder count values
(define-read-only (calculate-sqrt (n uint))
  (if (<= n u1)
    n
    (if (<= n u4)
      u2
      (if (<= n u9)
        u3
        (if (<= n u16)
          u4
          (if (<= n u25)
            u5
            (if (<= n u36)
              u6
              (if (<= n u49)
                u7
                (if (<= n u64)
                  u8
                  (if (<= n u81)
                    u9
                    (if (<= n u100)
                      u10
                      (if (<= n u144)
                        u12
                        (if (<= n u196)
                          u14
                          (if (<= n u256)
                            u16
                            (if (<= n u400)
                              u20
                              (if (<= n u625)
                                u25
                                (if (<= n u900)
                                  u30
                                  (if (<= n u1600)
                                    u40
                                    (if (<= n u2500)
                                      u50
                                      (if (<= n u10000)
                                        u100
                                        (if (<= n u40000)
                                          u200
                                          (if (<= n u90000)
                                            u300
                                            (if (<= n u160000)
                                              u400
                                              (if (<= n u1000000)
                                                u1000
                                                u1000
                                              )
                                            )
                                          )
                                        )
                                      )
                                    )
                                  )
                                )
                              )
                            )
                          )
                        )
                      )
                    )
                  )
                )
              )
            )
          )
        )
      )
    )
  )
)

;; Calculate matching allocation for a proposal using quadratic formula
(define-read-only (calculate-matching-allocation (window-id uint) (proposal-id uint))
  (let
    (
      (window-data (unwrap! (get-allocation-window window-id) u0))
      (proposal-data (unwrap! (get-proposal window-id proposal-id) u0))
      (treasury-balance (get matching-treasury window-data))
      (stakeholder-total (get stakeholder-count proposal-data))
    )
    ;; Quadratic funding formula: sqrt(stakeholder-count) * base-amount
    ;; In production, calculate sum of sqrt of individual stakes
    (if (> stakeholder-total u0)
      (* (calculate-sqrt stakeholder-total) u1000000) ;; 1 STX per sqrt of stakeholders
      u0
    )
  )
)

;; Public functions

;; Initialize a new allocation window
(define-public (open-window 
  (window-title (string-ascii 50))
  (window-description (string-ascii 500))
  (duration-blocks uint))
  (let
    (
      (new-window-id (+ (var-get window-counter) u1))
      (opening-block stacks-block-height)
      (closing-block (+ stacks-block-height duration-blocks))
    )
    (map-set allocation-windows new-window-id {
      window-title: window-title,
      window-description: window-description,
      coordinator: tx-sender,
      matching-treasury: u0,
      stake-aggregate: u0,
      opening-block: opening-block,
      closing-block: closing-block,
      stakes-active: true,
      completed: false
    })
    (var-set window-counter new-window-id)
    (map-set proposal-counter new-window-id u0)
    (ok new-window-id)
  )
)

;; Contribute to matching treasury
(define-public (contribute-treasury (window-id uint) (amount uint))
  (let
    (
      (window-data (unwrap! (get-allocation-window window-id) err-entry-not-found))
    )
    (asserts! (> amount u0) err-invalid-input)
    (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
    (map-set allocation-windows window-id
      (merge window-data { matching-treasury: (+ (get matching-treasury window-data) amount) })
    )
    (ok true)
  )
)

;; Submit a proposal to an allocation window
(define-public (add-proposal
  (window-id uint)
  (proposal-title (string-ascii 50))
  (proposal-description (string-ascii 500)))
  (let
    (
      (window-data (unwrap! (get-allocation-window window-id) err-entry-not-found))
      (current-proposal-count (get-proposal-count window-id))
      (new-proposal-id (+ current-proposal-count u1))
    )
    (asserts! (get stakes-active window-data) err-window-inactive)
    (asserts! (< stacks-block-height (get closing-block window-data)) err-window-closed)
    
    (map-set proposals 
      { window-id: window-id, proposal-id: new-proposal-id }
      {
        proposer: tx-sender,
        proposal-title: proposal-title,
        proposal-description: proposal-description,
        stakes-received: u0,
        stakeholder-count: u0,
        open: true
      }
    )
    (map-set proposal-counter window-id new-proposal-id)
    (ok new-proposal-id)
  )
)

;; Stake resources on a proposal
(define-public (stake-proposal (window-id uint) (proposal-id uint) (amount uint))
  (let
    (
      (window-data (unwrap! (get-allocation-window window-id) err-entry-not-found))
      (proposal-data (unwrap! (get-proposal window-id proposal-id) err-entry-not-found))
      (previous-stake (get-stake window-id proposal-id tx-sender))
    )
    (asserts! (get stakes-active window-data) err-window-inactive)
    (asserts! (>= stacks-block-height (get opening-block window-data)) err-window-inactive)
    (asserts! (< stacks-block-height (get closing-block window-data)) err-window-closed)
    (asserts! (> amount u0) err-invalid-input)
    (asserts! (is-none previous-stake) err-stake-exists)
    
    ;; Transfer STX to contract
    (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
    
    ;; Record stake
    (map-set stake-records
      { window-id: window-id, proposal-id: proposal-id, stakeholder: tx-sender }
      { stake-size: amount, stake-block: stacks-block-height }
    )
    
    ;; Update proposal stats
    (map-set proposals
      { window-id: window-id, proposal-id: proposal-id }
      (merge proposal-data {
        stakes-received: (+ (get stakes-received proposal-data) amount),
        stakeholder-count: (+ (get stakeholder-count proposal-data) u1)
      })
    )
    
    ;; Update window stats
    (map-set allocation-windows window-id
      (merge window-data {
        stake-aggregate: (+ (get stake-aggregate window-data) amount)
      })
    )
    
    (ok true)
  )
)

;; Finalize allocation window and enable disbursements
(define-public (close-window (window-id uint))
  (let
    (
      (window-data (unwrap! (get-allocation-window window-id) err-entry-not-found))
    )
    (asserts! (is-eq tx-sender (get coordinator window-data)) err-unauthorized-action)
    (asserts! (>= stacks-block-height (get closing-block window-data)) err-window-inactive)
    (asserts! (not (get completed window-data)) err-entry-duplicate)
    
    (map-set allocation-windows window-id
      (merge window-data { completed: true, stakes-active: false })
    )
    (ok true)
  )
)

;; Claim allocated funds (for proposers after window closes)
(define-public (claim-allocation (window-id uint) (proposal-id uint))
  (let
    (
      (window-data (unwrap! (get-allocation-window window-id) err-entry-not-found))
      (proposal-data (unwrap! (get-proposal window-id proposal-id) err-entry-not-found))
      (matching-amount (calculate-matching-allocation window-id proposal-id))
      (total-allocation (+ (get stakes-received proposal-data) matching-amount))
    )
    (asserts! (is-eq tx-sender (get proposer proposal-data)) err-unauthorized-action)
    (asserts! (get completed window-data) err-window-inactive)
    
    ;; Transfer funds from contract to proposer
    (try! (as-contract (stx-transfer? total-allocation tx-sender (get proposer proposal-data))))
    
    ;; Mark proposal as finalized
    (map-set proposals
      { window-id: window-id, proposal-id: proposal-id }
      (merge proposal-data { open: false })
    )
    
    (ok total-allocation)
  )
)

;; Admin function to modify treasury commission
(define-public (set-commission (new-commission uint))
  (begin
    (asserts! (is-eq tx-sender treasury-steward) err-steward-only)
    (asserts! (<= new-commission u1000) err-invalid-input) ;; Max 10%
    (var-set treasury-commission-bps new-commission)
    (ok true)
  )
)