;; title: reef-conservation-tokens
;; version:
;; summary:
;; description:
;; ReefFi - Reef Conservation Tokens
;; Manages conservation tokens, staking, and reward distribution for coral reef protection

;; Constants for error handling
(define-constant ERR-TOKEN-NOT-FOUND (err u700))
(define-constant ERR-INSUFFICIENT-BALANCE (err u701))
(define-constant ERR-INVALID-STAKING-PERIOD (err u702))
(define-constant ERR-UNAUTHORIZED-OPERATION (err u705))
(define-constant ERR-MIN-STAKING-PERIOD-NOT-MET (err u706))
(define-constant ERR-CONSERVATION-COMMITMENT-EXPIRED (err u710))
(define-constant ERR-INVALID-REEF-COORDINATES (err u709))
(define-constant ERR-ALREADY-STAKED (err u711))
(define-constant ERR-NOT-STAKED (err u712))
(define-constant ERR-INVALID-TOKEN-AMOUNT (err u713))
(define-constant ERR-TRANSFER-FAILED (err u714))

;; Token status constants
(define-constant STATUS-ACTIVE "active")
(define-constant STATUS-STAKED "staked")
(define-constant STATUS-BURNED "burned")
(define-constant STATUS-EXPIRED "expired")

;; Staking constants
(define-constant MIN-STAKING-PERIOD u15552000)  ;; 6 months in blocks (assuming 10 min blocks)
(define-constant MAX-STAKING-PERIOD u157680000) ;; 5 years in blocks
(define-constant BASE-REWARD-RATE u100)         ;; Base reward: 1% per period (100 basis points)
(define-constant EARLY-UNSTAKE-PENALTY u1000)   ;; 10% penalty (1000 basis points)

;; Conservation area limits
(define-constant MIN-CONSERVATION-AREA u10000)   ;; Minimum 10,000 square meters
(define-constant MAX-CONSERVATION-AREA u100000000) ;; Maximum 100,000,000 square meters

;; Contract management
(define-data-var contract-admin principal tx-sender)
(define-data-var token-counter uint u0)
(define-data-var total-tokens-minted uint u0)
(define-data-var total-tokens-staked uint u0)
(define-data-var total-rewards-distributed uint u0)
(define-data-var conservation-fund uint u0)

;; Data structures

;; Conservation tokens
(define-map conservation-tokens
  { token-id: uint }
  {
    reef-location: (string-ascii 100),
    coordinates: (string-ascii 50),
    conservation-area: uint,
    token-holder: principal,
    minted-at: uint,
    token-amount: uint,
    impact-score: uint,
    rewards-earned: uint,
    status: (string-ascii 20)
  }
)

;; Staking information
(define-map token-stakes
  { token-id: uint }
  {
    staker: principal,
    staked-amount: uint,
    staking-period: uint,
    staked-at: uint,
    expected-end: uint,
    rewards-accrued: uint,
    early-unstake: bool
  }
)

;; User balances and staking info
(define-map user-balances
  { user: principal }
  {
    total-tokens: uint,
    total-staked: uint,
    active-stakes: uint,
    total-rewards: uint,
    reputation-score: uint,
    conservation-level: uint
  }
)

;; Reward distribution records
(define-map reward-distributions
  { distribution-id: uint }
  {
    token-id: uint,
    recipient: principal,
    reward-amount: uint,
    distribution-date: uint,
    impact-based: bool,
    staking-based: bool
  }
)

;; Conservation impact tracking
(define-map impact-assessments
  { token-id: uint, assessment-period: uint }
  {
    coral-coverage-score: uint,
    water-quality-score: uint,
    biodiversity-score: uint,
    restoration-score: uint,
    overall-impact: uint,
    assessed-at: uint,
    verified: bool
  }
)

;; Token transfer records
(define-map token-transfers
  { transfer-id: uint }
  {
    token-id: uint,
    from: principal,
    to: principal,
    amount: uint,
    transfer-date: uint,
    transfer-type: (string-ascii 20)
  }
)

;; Helper Functions

;; Check if caller is contract admin
(define-private (is-contract-admin)
  (is-eq tx-sender (var-get contract-admin))
)

;; Get next token ID
(define-private (get-next-token-id)
  (begin
    (var-set token-counter (+ (var-get token-counter) u1))
    (var-get token-counter)
  )
)

;; Calculate staking rewards based on period and amount
(define-private (calculate-staking-rewards
    (staked-amount uint)
    (staking-period uint)
    (impact-score uint)
  )
  (let
    (
      (base-reward (/ (* staked-amount BASE-REWARD-RATE) u10000))
      (period-multiplier (/ staking-period MIN-STAKING-PERIOD))
      (impact-multiplier (+ u100 (/ impact-score u10)))  ;; Impact bonus up to 10x
    )
    (/ (* (* base-reward period-multiplier) impact-multiplier) u100)
  )
)

;; Calculate conservation impact score
(define-private (calculate-impact-score
    (coral-coverage uint)
    (water-quality uint)
    (biodiversity uint)
    (restoration uint)
  )
  (let
    (
      (coral-weight u30)      ;; 30% weight
      (water-weight u25)      ;; 25% weight
      (biodiversity-weight u25) ;; 25% weight
      (restoration-weight u20) ;; 20% weight
    )
    (/
      (+
        (* coral-coverage coral-weight)
        (* water-quality water-weight)
        (* biodiversity biodiversity-weight)
        (* restoration restoration-weight)
      )
      u100
    )
  )
)

;; Validate conservation area size
(define-private (is-valid-conservation-area (area uint))
  (and (>= area MIN-CONSERVATION-AREA) (<= area MAX-CONSERVATION-AREA))
)

;; Validate staking period
(define-private (is-valid-staking-period (period uint))
  (and (>= period MIN-STAKING-PERIOD) (<= period MAX-STAKING-PERIOD))
)

;; Public Functions

;; Mint conservation tokens for specific reef areas
(define-public (mint-conservation-token
    (reef-location (string-ascii 100))
    (coordinates (string-ascii 50))
    (conservation-area uint)
    (token-amount uint)
  )
  (let
    (
      (token-id (get-next-token-id))
      (holder tx-sender)
    )
    ;; Validate inputs
    (asserts! (> (len reef-location) u0) ERR-INVALID-REEF-COORDINATES)
    (asserts! (> (len coordinates) u0) ERR-INVALID-REEF-COORDINATES)
    (asserts! (is-valid-conservation-area conservation-area) ERR-INVALID-REEF-COORDINATES)
    (asserts! (> token-amount u0) ERR-INVALID-TOKEN-AMOUNT)
    
    ;; Create conservation token
    (map-set conservation-tokens
      { token-id: token-id }
      {
        reef-location: reef-location,
        coordinates: coordinates,
        conservation-area: conservation-area,
        token-holder: holder,
        minted-at: burn-block-height,
        token-amount: token-amount,
        impact-score: u0,  ;; Initial impact score
        rewards-earned: u0,
        status: STATUS-ACTIVE
      }
    )
    
    ;; Update user balance
    (match (map-get? user-balances { user: holder })
      user-info
        (map-set user-balances
          { user: holder }
          (merge user-info {
            total-tokens: (+ (get total-tokens user-info) token-amount),
            conservation-level: (+ (get conservation-level user-info) u1)
          })
        )
      ;; Create new user balance record
      (map-set user-balances
        { user: holder }
        {
          total-tokens: token-amount,
          total-staked: u0,
          active-stakes: u0,
          total-rewards: u0,
          reputation-score: u100,  ;; Starting reputation
          conservation-level: u1
        }
      )
    )
    
    ;; Update system totals
    (var-set total-tokens-minted (+ (var-get total-tokens-minted) token-amount))
    
    (ok token-id)
  )
)

;; Stake conservation tokens for rewards
(define-public (stake-tokens
    (token-id uint)
    (staked-amount uint)
    (staking-period uint)
  )
  (let
    (
      (staker tx-sender)
      (expected-end (+ burn-block-height staking-period))
    )
    ;; Validate inputs
    (asserts! (is-valid-staking-period staking-period) ERR-INVALID-STAKING-PERIOD)
    (asserts! (> staked-amount u0) ERR-INVALID-TOKEN-AMOUNT)
    
    ;; Check if token exists and user owns it
    (match (map-get? conservation-tokens { token-id: token-id })
      token-info
        (begin
          (asserts! (is-eq (get token-holder token-info) staker) ERR-UNAUTHORIZED-OPERATION)
          (asserts! (>= (get token-amount token-info) staked-amount) ERR-INSUFFICIENT-BALANCE)
          (asserts! (is-eq (get status token-info) STATUS-ACTIVE) ERR-ALREADY-STAKED)
          
          ;; Check if token is not already staked
          (asserts! (is-none (map-get? token-stakes { token-id: token-id }))
                   ERR-ALREADY-STAKED)
          
          ;; Create stake record
          (map-set token-stakes
            { token-id: token-id }
            {
              staker: staker,
              staked-amount: staked-amount,
              staking-period: staking-period,
              staked-at: burn-block-height,
              expected-end: expected-end,
              rewards-accrued: u0,
              early-unstake: false
            }
          )
          
          ;; Update token status
          (map-set conservation-tokens
            { token-id: token-id }
            (merge token-info { status: STATUS-STAKED })
          )
          
          ;; Update user balance
          (match (map-get? user-balances { user: staker })
            user-info
              (map-set user-balances
                { user: staker }
                (merge user-info {
                  total-staked: (+ (get total-staked user-info) staked-amount),
                  active-stakes: (+ (get active-stakes user-info) u1)
                })
              )
            false
          )
          
          ;; Update system totals
          (var-set total-tokens-staked (+ (var-get total-tokens-staked) staked-amount))
          
          (ok token-id)
        )
      ERR-TOKEN-NOT-FOUND
    )
  )
)

;; Unstake tokens and claim rewards
(define-public (unstake-tokens (token-id uint))
  (let
    (
      (unstaker tx-sender)
    )
    ;; Check if stake exists
    (match (map-get? token-stakes { token-id: token-id })
      stake-info
        (begin
          (asserts! (is-eq (get staker stake-info) unstaker) ERR-UNAUTHORIZED-OPERATION)
          
          (let
            (
              (is-early (< burn-block-height (get expected-end stake-info)))
              (staked-amount (get staked-amount stake-info))
              (impact-score (default-to u0 (get impact-score (map-get? conservation-tokens { token-id: token-id }))))
              (calculated-rewards (calculate-staking-rewards staked-amount (get staking-period stake-info) impact-score))
              (final-rewards (if is-early
                              (- calculated-rewards (/ (* calculated-rewards EARLY-UNSTAKE-PENALTY) u10000))
                              calculated-rewards))
              (penalty-amount (if is-early
                               (/ (* calculated-rewards EARLY-UNSTAKE-PENALTY) u10000)
                               u0))
            )
            
            ;; Remove stake record
            (map-delete token-stakes { token-id: token-id })
            
            ;; Update token status back to active
            (match (map-get? conservation-tokens { token-id: token-id })
              token-info
                (map-set conservation-tokens
                  { token-id: token-id }
                  (merge token-info {
                    status: STATUS-ACTIVE,
                    rewards-earned: (+ (get rewards-earned token-info) final-rewards)
                  })
                )
              false
            )
            
            ;; Update user balance
            (match (map-get? user-balances { user: unstaker })
              user-info
                (map-set user-balances
                  { user: unstaker }
                  (merge user-info {
                    total-staked: (- (get total-staked user-info) staked-amount),
                    active-stakes: (- (get active-stakes user-info) u1),
                    total-rewards: (+ (get total-rewards user-info) final-rewards),
                    reputation-score: (if is-early
                                       (- (get reputation-score user-info) u10)
                                       (+ (get reputation-score user-info) u5))
                  })
                )
              false
            )
            
            ;; Update system totals
            (var-set total-tokens-staked (- (var-get total-tokens-staked) staked-amount))
            (var-set total-rewards-distributed (+ (var-get total-rewards-distributed) final-rewards))
            (var-set conservation-fund (+ (var-get conservation-fund) penalty-amount))
            
            (ok final-rewards)
          )
        )
      ERR-NOT-STAKED
    )
  )
)

;; Transfer conservation tokens
(define-public (transfer-tokens
    (token-id uint)
    (recipient principal)
    (amount uint)
  )
  (let
    (
      (sender tx-sender)
    )
    ;; Check if token exists and sender owns it
    (match (map-get? conservation-tokens { token-id: token-id })
      token-info
        (begin
          (asserts! (is-eq (get token-holder token-info) sender) ERR-UNAUTHORIZED-OPERATION)
          (asserts! (>= (get token-amount token-info) amount) ERR-INSUFFICIENT-BALANCE)
          (asserts! (is-eq (get status token-info) STATUS-ACTIVE) ERR-ALREADY-STAKED)
          
          ;; Update token holder if transferring full amount
          (if (is-eq amount (get token-amount token-info))
            ;; Full transfer - change owner
            (map-set conservation-tokens
              { token-id: token-id }
              (merge token-info { token-holder: recipient })
            )
            ;; Partial transfer - reduce amount (simplified implementation)
            (map-set conservation-tokens
              { token-id: token-id }
              (merge token-info { token-amount: (- (get token-amount token-info) amount) })
            )
          )
          
          ;; Update sender balance
          (match (map-get? user-balances { user: sender })
            sender-info
              (map-set user-balances
                { user: sender }
                (merge sender-info {
                  total-tokens: (- (get total-tokens sender-info) amount)
                })
              )
            false
          )
          
          ;; Update recipient balance
          (match (map-get? user-balances { user: recipient })
            recipient-info
              (map-set user-balances
                { user: recipient }
                (merge recipient-info {
                  total-tokens: (+ (get total-tokens recipient-info) amount)
                })
              )
            ;; Create new balance for recipient
            (map-set user-balances
              { user: recipient }
              {
                total-tokens: amount,
                total-staked: u0,
                active-stakes: u0,
                total-rewards: u0,
                reputation-score: u100,
                conservation-level: u1
              }
            )
          )
          
          (ok true)
        )
      ERR-TOKEN-NOT-FOUND
    )
  )
)

;; Burn tokens for carbon offsetting
(define-public (burn-tokens
    (token-id uint)
    (burn-amount uint)
  )
  (let
    (
      (burner tx-sender)
    )
    ;; Check if token exists and user owns it
    (match (map-get? conservation-tokens { token-id: token-id })
      token-info
        (begin
          (asserts! (is-eq (get token-holder token-info) burner) ERR-UNAUTHORIZED-OPERATION)
          (asserts! (>= (get token-amount token-info) burn-amount) ERR-INSUFFICIENT-BALANCE)
          (asserts! (is-eq (get status token-info) STATUS-ACTIVE) ERR-ALREADY-STAKED)
          
          ;; Update token amount or status
          (if (is-eq burn-amount (get token-amount token-info))
            ;; Full burn - mark as burned
            (map-set conservation-tokens
              { token-id: token-id }
              (merge token-info {
                token-amount: u0,
                status: STATUS-BURNED
              })
            )
            ;; Partial burn - reduce amount
            (map-set conservation-tokens
              { token-id: token-id }
              (merge token-info {
                token-amount: (- (get token-amount token-info) burn-amount)
              })
            )
          )
          
          ;; Update user balance
          (match (map-get? user-balances { user: burner })
            user-info
              (map-set user-balances
                { user: burner }
                (merge user-info {
                  total-tokens: (- (get total-tokens user-info) burn-amount),
                  reputation-score: (+ (get reputation-score user-info) u20) ;; Bonus for offsetting
                })
              )
            false
          )
          
          (ok burn-amount)
        )
      ERR-TOKEN-NOT-FOUND
    )
  )
)

;; Read-only Functions

;; Get token details
(define-read-only (get-token-details (token-id uint))
  (map-get? conservation-tokens { token-id: token-id })
)

;; Get user balance and staking info
(define-read-only (get-user-balance (user principal))
  (map-get? user-balances { user: user })
)

;; Get staking information
(define-read-only (get-staking-info (token-id uint))
  (map-get? token-stakes { token-id: token-id })
)

;; Calculate potential rewards for a stake
(define-read-only (calculate-rewards
    (token-id uint)
    (staking-period uint)
  )
  (match (map-get? conservation-tokens { token-id: token-id })
    token-info
      (ok (calculate-staking-rewards
           (get token-amount token-info)
           staking-period
           (get impact-score token-info)))
    ERR-TOKEN-NOT-FOUND
  )
)

;; Get reef impact score
(define-read-only (get-reef-impact-score (token-id uint) (assessment-period uint))
  (map-get? impact-assessments { token-id: token-id, assessment-period: assessment-period })
)

;; Get system statistics
(define-read-only (get-system-statistics)
  {
    total-tokens-minted: (var-get total-tokens-minted),
    total-tokens-staked: (var-get total-tokens-staked),
    total-rewards-distributed: (var-get total-rewards-distributed),
    conservation-fund: (var-get conservation-fund),
    total-tokens-created: (var-get token-counter)
  }
)

;; Administrative Functions

;; Update impact assessment (admin or authorized assessor)
(define-public (update-impact-assessment
    (token-id uint)
    (assessment-period uint)
    (coral-coverage uint)
    (water-quality uint)
    (biodiversity uint)
    (restoration uint)
  )
  (let
    (
      (assessor tx-sender)
      (overall-impact (calculate-impact-score coral-coverage water-quality biodiversity restoration))
    )
    ;; In a full implementation, would check if assessor is authorized
    ;; For now, allowing any user to submit assessments
    
    ;; Record impact assessment
    (map-set impact-assessments
      { token-id: token-id, assessment-period: assessment-period }
      {
        coral-coverage-score: coral-coverage,
        water-quality-score: water-quality,
        biodiversity-score: biodiversity,
        restoration-score: restoration,
        overall-impact: overall-impact,
        assessed-at: burn-block-height,
        verified: (is-contract-admin) ;; Auto-verify if admin
      }
    )
    
    ;; Update token's impact score
    (match (map-get? conservation-tokens { token-id: token-id })
      token-info
        (map-set conservation-tokens
          { token-id: token-id }
          (merge token-info { impact-score: overall-impact })
        )
      false
    )
    
    (ok overall-impact)
  )
)

;; Transfer admin privileges (admin only)
(define-public (transfer-admin (new-admin principal))
  (begin
    (asserts! (is-contract-admin) ERR-UNAUTHORIZED-OPERATION)
    (var-set contract-admin new-admin)
    (ok new-admin)
  )
)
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

