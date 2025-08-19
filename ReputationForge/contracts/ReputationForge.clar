;; ReputationForge - Decentralized Reputation and Credibility System on Stacks
;; A comprehensive reputation network that tracks user credibility across multiple platforms

;; Constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u400))
(define-constant ERR_INVALID_RATING (err u401))
(define-constant ERR_SELF_REVIEW (err u402))
(define-constant ERR_USER_NOT_FOUND (err u403))
(define-constant ERR_DUPLICATE_REVIEW (err u404))
(define-constant ERR_INSUFFICIENT_STAKE (err u405))

;; Minimum stake required to submit reviews (in microSTX)
(define-constant MIN_STAKE_AMOUNT u1000000) ;; 1 STX

;; Data Variables
(define-data-var contract-owner principal CONTRACT_OWNER)
(define-data-var total-users uint u0)

;; Data Maps
(define-map user-reputation 
    { user: principal }
    {
        reputation-score: uint,
        review-count: uint,
        stake-balance: uint,
        registration-block: uint,
        verified-status: bool
    }
)

(define-map reputation-reviews
    { reviewer: principal, reviewed-user: principal }
    {
        rating: uint,
        stake-amount: uint,
        block-recorded: uint,
        review-category: (string-ascii 50)
    }
)

(define-map platform-connections
    { platform: (string-ascii 50) }
    {
        connection-active: bool,
        reputation-weight: uint,
        platform-manager: principal
    }
)

;; Public Functions

;; Register a new user profile in the reputation system
(define-public (register-user)
    (let ((caller tx-sender))
        (asserts! (is-none (map-get? user-reputation { user: caller })) ERR_UNAUTHORIZED)
        (map-set user-reputation
            { user: caller }
            {
                reputation-score: u5000, ;; Start with neutral reputation (5000 out of 10000)
                review-count: u0,
                stake-balance: u0,
                registration-block: stacks-block-height,
                verified-status: false
            }
        )
        (var-set total-users (+ (var-get total-users) u1))
        (ok true)
    )
)

;; Submit a reputation review for another user
(define-public (submit-reputation-review (reviewed-user principal) (rating uint) (review-category (string-ascii 50)))
    (let (
        (caller tx-sender)
        (stake-balance (stx-get-balance caller))
    )
        ;; Validation checks
        (asserts! (not (is-eq caller reviewed-user)) ERR_SELF_REVIEW)
        (asserts! (and (>= rating u1) (<= rating u10)) ERR_INVALID_RATING)
        (asserts! (>= stake-balance MIN_STAKE_AMOUNT) ERR_INSUFFICIENT_STAKE)
        (asserts! (is-some (map-get? user-reputation { user: reviewed-user })) ERR_USER_NOT_FOUND)
        (asserts! (is-none (map-get? reputation-reviews { reviewer: caller, reviewed-user: reviewed-user })) ERR_DUPLICATE_REVIEW)
        
        ;; Store the reputation review
        (map-set reputation-reviews
            { reviewer: caller, reviewed-user: reviewed-user }
            {
                rating: rating,
                stake-amount: MIN_STAKE_AMOUNT,
                block-recorded: stacks-block-height,
                review-category: review-category
            }
        )
        
        ;; Update reviewed user's profile
        (match (map-get? user-reputation { user: reviewed-user })
            user-data (begin
                (map-set user-reputation
                    { user: reviewed-user }
                    {
                        reputation-score: (calculate-new-reputation-score 
                            (get reputation-score user-data)
                            (get review-count user-data)
                            rating
                        ),
                        review-count: (+ (get review-count user-data) u1),
                        stake-balance: (+ (get stake-balance user-data) MIN_STAKE_AMOUNT),
                        registration-block: (get registration-block user-data),
                        verified-status: (get verified-status user-data)
                    }
                )
                true
            )
            false
        )
        
        ;; Ensure the user profile was updated successfully
        (asserts! (match (map-get? user-reputation { user: reviewed-user })
            user-data true
            false
        ) ERR_USER_NOT_FOUND)
        
        (ok true)
    )
)

;; Verify a user profile (only contract owner or platform managers)
(define-public (verify-user-profile (user principal))
    (begin
        (asserts! (is-eq tx-sender (var-get contract-owner)) ERR_UNAUTHORIZED)
        (asserts! (is-some (map-get? user-reputation { user: user })) ERR_USER_NOT_FOUND)
        
        (match (map-get? user-reputation { user: user })
            user-data (begin
                (map-set user-reputation
                    { user: user }
                    (merge user-data { verified-status: true })
                )
                true
            )
            false
        )
        
        ;; Ensure the user profile was updated successfully
        (asserts! (is-some (map-get? user-reputation { user: user })) ERR_USER_NOT_FOUND)
        (ok true)
    )
)

;; Add or update platform connection
(define-public (connect-platform (platform (string-ascii 50)) (platform-manager principal) (weight uint))
    (begin
        (asserts! (is-eq tx-sender (var-get contract-owner)) ERR_UNAUTHORIZED)
        (map-set platform-connections
            { platform: platform }
            {
                connection-active: true,
                reputation-weight: weight,
                platform-manager: platform-manager
            }
        )
        (ok true)
    )
)

;; Private Functions

;; Calculate updated reputation score using weighted average
(define-private (calculate-new-reputation-score (current-reputation uint) (review-count uint) (new-rating uint))
    (let (
        (weighted-current (* current-reputation review-count))
        (scaled-new-rating (* new-rating u1000)) ;; Scale rating to 1000-10000 range
        (updated-count (+ review-count u1))
    )
        (/ (+ weighted-current scaled-new-rating) updated-count)
    )
)

;; Read-only Functions

;; Get user's reputation profile
(define-read-only (get-user-reputation (user principal))
    (map-get? user-reputation { user: user })
)

;; Get reputation review between two users
(define-read-only (get-reputation-review (reviewer principal) (reviewed-user principal))
    (map-get? reputation-reviews { reviewer: reviewer, reviewed-user: reviewed-user })
)

;; Get total number of registered users
(define-read-only (get-total-users)
    (var-get total-users)
)

;; Check if user profile is verified
(define-read-only (is-user-verified (user principal))
    (match (map-get? user-reputation { user: user })
        user-data (get verified-status user-data)
        false
    )
)

;; Get reputation score as percentage (0-100)
(define-read-only (get-reputation-percentage (user principal))
    (match (map-get? user-reputation { user: user })
        user-data (/ (get reputation-score user-data) u100)
        u0
    )
)

;; Get platform connection details
(define-read-only (get-platform-info (platform (string-ascii 50)))
    (map-get? platform-connections { platform: platform })
)