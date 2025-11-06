;; hot-take-formatter.clar
;; Turns lukewarm ideas into viral thread starters

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-voted (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-take (err u104))
(define-constant err-already-viral (err u105))

;; Data Variables
(define-data-var take-counter uint u0)
(define-data-var virality-threshold uint u10)
(define-data-var max-take-length uint u280)

;; Data Maps
(define-map takes
  uint
  {
    author: principal,
    original-content: (string-ascii 280),
    formatted-content: (string-ascii 280),
    upvotes: uint,
    downvotes: uint,
    is-viral: bool,
    timestamp: uint,
    engagement-score: uint
  }
)

(define-map user-votes
  { take-id: uint, voter: principal }
  { vote-type: bool, timestamp: uint }
)

(define-map user-reputation
  principal
  {
    total-takes: uint,
    viral-takes: uint,
    reputation-score: uint,
    total-votes-received: uint
  }
)

(define-map take-voters
  { take-id: uint }
  { voter-count: uint }
)

;; Private Functions
(define-private (calculate-engagement-score (upvotes uint) (downvotes uint))
  (if (> upvotes downvotes)
    (- upvotes downvotes)
    u0
  )
)

(define-private (update-virality-status (take-id uint) (current-score uint))
  (>= current-score (var-get virality-threshold))
)

(define-private (increment-reputation (author principal) (is-viral bool))
  (let
    (
      (current-rep (default-to 
        { total-takes: u0, viral-takes: u0, reputation-score: u0, total-votes-received: u0 }
        (map-get? user-reputation author)
      ))
    )
    (map-set user-reputation author
      {
        total-takes: (+ (get total-takes current-rep) u1),
        viral-takes: (if is-viral (+ (get viral-takes current-rep) u1) (get viral-takes current-rep)),
        reputation-score: (+ (get reputation-score current-rep) (if is-viral u10 u1)),
        total-votes-received: (get total-votes-received current-rep)
      }
    )
  )
)

(define-private (format-hot-take (original (string-ascii 280)))
  ;; In a real implementation, this would apply sophisticated formatting
  ;; For now, we return the original with implicit formatting applied
  original
)

;; Read-Only Functions
(define-read-only (get-take (take-id uint))
  (ok (map-get? takes take-id))
)

(define-read-only (get-take-counter)
  (ok (var-get take-counter))
)

(define-read-only (get-user-vote (take-id uint) (voter principal))
  (ok (map-get? user-votes { take-id: take-id, voter: voter }))
)

(define-read-only (get-user-reputation (user principal))
  (ok (map-get? user-reputation user))
)

(define-read-only (has-user-voted (take-id uint) (voter principal))
  (ok (is-some (map-get? user-votes { take-id: take-id, voter: voter })))
)

(define-read-only (get-virality-threshold)
  (ok (var-get virality-threshold))
)

(define-read-only (get-engagement-score (take-id uint))
  (match (map-get? takes take-id)
    take (ok (get engagement-score take))
    err-not-found
  )
)

(define-read-only (is-take-viral (take-id uint))
  (match (map-get? takes take-id)
    take (ok (get is-viral take))
    err-not-found
  )
)

(define-read-only (get-voter-count (take-id uint))
  (ok (default-to { voter-count: u0 } (map-get? take-voters { take-id: take-id })))
)

;; Public Functions
(define-public (submit-take (content (string-ascii 280)))
  (let
    (
      (take-id (+ (var-get take-counter) u1))
      (formatted (format-hot-take content))
    )
    (asserts! (> (len content) u0) err-invalid-take)
    (asserts! (<= (len content) (var-get max-take-length)) err-invalid-take)
    
    (map-set takes take-id
      {
        author: tx-sender,
        original-content: content,
        formatted-content: formatted,
        upvotes: u0,
        downvotes: u0,
        is-viral: false,
        timestamp: stacks-block-height,
        engagement-score: u0
      }
    )
    
    (var-set take-counter take-id)
    (increment-reputation tx-sender false)
    (ok take-id)
  )
)

(define-public (vote-on-take (take-id uint) (upvote bool))
  (let
    (
      (take (unwrap! (map-get? takes take-id) err-not-found))
      (voter tx-sender)
      (current-voters (default-to { voter-count: u0 } (map-get? take-voters { take-id: take-id })))
    )
    (asserts! (is-none (map-get? user-votes { take-id: take-id, voter: voter })) err-already-voted)
    (asserts! (not (is-eq voter (get author take))) err-unauthorized)
    
    (let
      (
        (new-upvotes (if upvote (+ (get upvotes take) u1) (get upvotes take)))
        (new-downvotes (if upvote (get downvotes take) (+ (get downvotes take) u1)))
        (new-score (calculate-engagement-score new-upvotes new-downvotes))
        (is-now-viral (update-virality-status take-id new-score))
      )
      
      (map-set user-votes { take-id: take-id, voter: voter }
        { vote-type: upvote, timestamp: stacks-block-height }
      )
      
      (map-set take-voters { take-id: take-id }
        { voter-count: (+ (get voter-count current-voters) u1) }
      )
      
      (map-set takes take-id (merge take
        {
          upvotes: new-upvotes,
          downvotes: new-downvotes,
          engagement-score: new-score,
          is-viral: is-now-viral
        }
      ))
      
      (if (and is-now-viral (not (get is-viral take)))
        (increment-reputation (get author take) true)
        true
      )
      
      (ok true)
    )
  )
)

(define-public (update-virality-threshold (new-threshold uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set virality-threshold new-threshold)
    (ok true)
  )
)

(define-public (remove-vote (take-id uint))
  (let
    (
      (take (unwrap! (map-get? takes take-id) err-not-found))
      (voter tx-sender)
      (vote-record (unwrap! (map-get? user-votes { take-id: take-id, voter: voter }) err-not-found))
    )
    (let
      (
        (was-upvote (get vote-type vote-record))
        (new-upvotes (if was-upvote (- (get upvotes take) u1) (get upvotes take)))
        (new-downvotes (if was-upvote (get downvotes take) (- (get downvotes take) u1)))
        (new-score (calculate-engagement-score new-upvotes new-downvotes))
      )
      
      (map-delete user-votes { take-id: take-id, voter: voter })
      
      (map-set takes take-id (merge take
        {
          upvotes: new-upvotes,
          downvotes: new-downvotes,
          engagement-score: new-score,
          is-viral: (update-virality-status take-id new-score)
        }
      ))
      
      (ok true)
    )
  )
)

;; title: hot-take-formatter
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

