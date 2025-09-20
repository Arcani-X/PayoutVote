
;; title: PayoutVote
;; version: 1.0.0
;; summary: A shareholder voting system for dividend policies and capital distribution strategies
;; description: This contract allows shareholders to propose and vote on dividend policies and capital distribution strategies

;; traits
;;

;; token definitions
;;

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-shareholder (err u101))
(define-constant err-proposal-not-found (err u102))
(define-constant err-proposal-expired (err u103))
(define-constant err-already-voted (err u104))
(define-constant err-insufficient-shares (err u105))
(define-constant err-proposal-not-active (err u106))

;; Minimum shares required to create a proposal
(define-constant min-proposal-shares u1000)

;; Voting period in blocks (approximately 1 week assuming 10 min blocks)
(define-constant voting-period u1008)

;; data vars
(define-data-var proposal-counter uint u0)
(define-data-var total-shares uint u0)

;; data maps
;; Shareholder registry
(define-map shareholders
  { address: principal }
  { shares: uint, active: bool })

;; Proposals for dividend/distribution policies
(define-map proposals
  { proposal-id: uint }
  {
    proposer: principal,
    title: (string-ascii 100),
    description: (string-ascii 500),
    proposal-type: (string-ascii 20), ;; "dividend" or "distribution"
    amount: uint,
    percentage: uint, ;; percentage of total funds to distribute
    start-block: uint,
    end-block: uint,
    votes-for: uint,
    votes-against: uint,
    status: (string-ascii 10) ;; "active", "passed", "rejected", "expired"
  })

;; Track individual votes
(define-map votes
  { proposal-id: uint, voter: principal }
  { vote: bool, shares: uint }) ;; true = for, false = against

;; public functions

;; Initialize the contract with the deployer as the first shareholder
(define-public (initialize (initial-shares uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set shareholders { address: tx-sender } { shares: initial-shares, active: true })
    (var-set total-shares initial-shares)
    (ok true)))

;; Add or update shareholder
(define-public (add-shareholder (shareholder principal) (shares uint))
  (let ((current-shares (default-to u0 (get shares (map-get? shareholders { address: shareholder })))))
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set shareholders { address: shareholder } { shares: shares, active: true })
    (var-set total-shares (+ (- (var-get total-shares) current-shares) shares))
    (ok true)))

;; Create a new proposal
(define-public (create-proposal
  (title (string-ascii 100))
  (description (string-ascii 500))
  (proposal-type (string-ascii 20))
  (amount uint)
  (percentage uint))
  (let (
    (shareholder-data (unwrap! (map-get? shareholders { address: tx-sender }) err-not-shareholder))
    (proposal-id (+ (var-get proposal-counter) u1))
    (start-block block-height)
    (end-block (+ block-height voting-period)))

    (asserts! (get active shareholder-data) err-not-shareholder)
    (asserts! (>= (get shares shareholder-data) min-proposal-shares) err-insufficient-shares)

    (map-set proposals
      { proposal-id: proposal-id }
      {
        proposer: tx-sender,
        title: title,
        description: description,
        proposal-type: proposal-type,
        amount: amount,
        percentage: percentage,
        start-block: start-block,
        end-block: end-block,
        votes-for: u0,
        votes-against: u0,
        status: "active"
      })

    (var-set proposal-counter proposal-id)
    (ok proposal-id)))

;; Vote on a proposal
(define-public (vote (proposal-id uint) (vote-for bool))
  (let (
    (proposal (unwrap! (map-get? proposals { proposal-id: proposal-id }) err-proposal-not-found))
    (shareholder-data (unwrap! (map-get? shareholders { address: tx-sender }) err-not-shareholder))
    (voter-shares (get shares shareholder-data)))

    (asserts! (get active shareholder-data) err-not-shareholder)
    (asserts! (is-eq (get status proposal) "active") err-proposal-not-active)
    (asserts! (<= block-height (get end-block proposal)) err-proposal-expired)
    (asserts! (is-none (map-get? votes { proposal-id: proposal-id, voter: tx-sender })) err-already-voted)

    ;; Record the vote
    (map-set votes
      { proposal-id: proposal-id, voter: tx-sender }
      { vote: vote-for, shares: voter-shares })

    ;; Update proposal vote counts
    (if vote-for
      (map-set proposals
        { proposal-id: proposal-id }
        (merge proposal { votes-for: (+ (get votes-for proposal) voter-shares) }))
      (map-set proposals
        { proposal-id: proposal-id }
        (merge proposal { votes-against: (+ (get votes-against proposal) voter-shares) })))

    (ok true)))

;; Finalize a proposal (check if it passed or failed)
(define-public (finalize-proposal (proposal-id uint))
  (let (
    (proposal (unwrap! (map-get? proposals { proposal-id: proposal-id }) err-proposal-not-found))
    (total-votes (+ (get votes-for proposal) (get votes-against proposal)))
    (majority-threshold (/ (var-get total-shares) u2))) ;; 50% + 1

    (asserts! (is-eq (get status proposal) "active") err-proposal-not-active)
    (asserts! (> block-height (get end-block proposal)) err-proposal-expired)

    ;; Determine result: need majority of total shares to pass
    (if (> (get votes-for proposal) majority-threshold)
      (begin
        (map-set proposals
          { proposal-id: proposal-id }
          (merge proposal { status: "passed" }))
        (ok "passed"))
      (begin
        (map-set proposals
          { proposal-id: proposal-id }
          (merge proposal { status: "rejected" }))
        (ok "rejected")))))

;; read only functions

;; Get shareholder information
(define-read-only (get-shareholder (address principal))
  (map-get? shareholders { address: address }))

;; Get proposal information
(define-read-only (get-proposal (proposal-id uint))
  (map-get? proposals { proposal-id: proposal-id }))

;; Get vote information
(define-read-only (get-vote (proposal-id uint) (voter principal))
  (map-get? votes { proposal-id: proposal-id, voter: voter }))

;; Get total shares
(define-read-only (get-total-shares)
  (var-get total-shares))

;; Get current proposal counter
(define-read-only (get-proposal-counter)
  (var-get proposal-counter))

;; Check if proposal is active and within voting period
(define-read-only (is-proposal-active (proposal-id uint))
  (match (map-get? proposals { proposal-id: proposal-id })
    proposal (and
      (is-eq (get status proposal) "active")
      (<= block-height (get end-block proposal)))
    false))

;; Get voting results for a proposal
(define-read-only (get-voting-results (proposal-id uint))
  (match (map-get? proposals { proposal-id: proposal-id })
    proposal (some {
      votes-for: (get votes-for proposal),
      votes-against: (get votes-against proposal),
      total-shares: (var-get total-shares),
      participation-rate: (/ (* (+ (get votes-for proposal) (get votes-against proposal)) u100) (var-get total-shares))
    })
    none))

;; private functions

;; Helper function to calculate voting power
(define-private (calculate-voting-power (shares uint))
  shares)

