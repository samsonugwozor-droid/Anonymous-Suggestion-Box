(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-voted (err u103))
(define-constant err-invalid-status (err u104))
(define-constant err-suggestion-closed (err u105))
(define-constant err-invalid-category (err u106))
(define-constant err-empty-content (err u107))
(define-constant err-invalid-priority (err u108))

(define-constant status-pending u0)
(define-constant status-under-review u1)
(define-constant status-approved u2)
(define-constant status-rejected u3)
(define-constant status-implemented u4)

(define-constant category-general u0)
(define-constant category-feature u1)
(define-constant category-bug u2)
(define-constant category-improvement u3)
(define-constant category-other u4)

(define-constant priority-low u0)
(define-constant priority-medium u1)
(define-constant priority-high u2)
(define-constant priority-critical u3)

(define-data-var suggestion-counter uint u0)
(define-data-var total-suggestions uint u0)
(define-data-var moderator-count uint u0)

(define-map suggestions
  uint
  {
    content: (string-utf8 500),
    category: uint,
    status: uint,
    priority: uint,
    upvotes: uint,
    downvotes: uint,
    submitted-at: uint,
    updated-at: uint,
    is-active: bool
  }
)

(define-map suggestion-votes
  { suggestion-id: uint, voter: principal }
  { vote-type: bool, voted-at: uint }
)

(define-map moderators
  principal
  { is-moderator: bool, added-at: uint }
)

(define-map user-stats
  principal
  {
    suggestions-submitted: uint,
    votes-cast: uint,
    last-activity: uint
  }
)

(define-private (is-moderator (user principal))
  (default-to false (get is-moderator (map-get? moderators user)))
)

(define-private (is-valid-category (category uint))
  (and (>= category category-general) (<= category category-other))
)

(define-private (is-valid-status (status uint))
  (and (>= status status-pending) (<= status status-implemented))
)

(define-private (is-valid-priority (priority uint))
  (and (>= priority priority-low) (<= priority priority-critical))
)

(define-private (update-user-stats (user principal) (field (string-ascii 20)))
  (let
    (
      (stats (default-to
        { suggestions-submitted: u0, votes-cast: u0, last-activity: u0 }
        (map-get? user-stats user)
      ))
    )
    (if (is-eq field "suggestion")
      (map-set user-stats user
        (merge stats {
          suggestions-submitted: (+ (get suggestions-submitted stats) u1),
          last-activity: stacks-block-height
        })
      )
      (map-set user-stats user
        (merge stats {
          votes-cast: (+ (get votes-cast stats) u1),
          last-activity: stacks-block-height
        })
      )
    )
    (ok true)
  )
)

(define-public (submit-suggestion (content (string-utf8 500)) (category uint))
  (let
    (
      (suggestion-id (+ (var-get suggestion-counter) u1))
    )
    (asserts! (> (len content) u0) err-empty-content)
    (asserts! (is-valid-category category) err-invalid-category)
    (map-set suggestions suggestion-id {
      content: content,
      category: category,
      status: status-pending,
      priority: priority-low,
      upvotes: u0,
      downvotes: u0,
      submitted-at: stacks-block-height,
      updated-at: stacks-block-height,
      is-active: true
    })
    (var-set suggestion-counter suggestion-id)
    (var-set total-suggestions (+ (var-get total-suggestions) u1))
    (unwrap-panic (update-user-stats tx-sender "suggestion"))
    (ok suggestion-id)
  )
)

(define-public (vote-suggestion (suggestion-id uint) (upvote bool))
  (let
    (
      (suggestion (unwrap! (map-get? suggestions suggestion-id) err-not-found))
      (vote-key { suggestion-id: suggestion-id, voter: tx-sender })
    )
    (asserts! (get is-active suggestion) err-suggestion-closed)
    (asserts! (is-none (map-get? suggestion-votes vote-key)) err-already-voted)
    (map-set suggestion-votes vote-key {
      vote-type: upvote,
      voted-at: stacks-block-height
    })
    (map-set suggestions suggestion-id
      (merge suggestion {
        upvotes: (if upvote (+ (get upvotes suggestion) u1) (get upvotes suggestion)),
        downvotes: (if upvote (get downvotes suggestion) (+ (get downvotes suggestion) u1)),
        updated-at: stacks-block-height
      })
    )
    (unwrap-panic (update-user-stats tx-sender "vote"))
    (ok true)
  )
)

(define-public (update-suggestion-status (suggestion-id uint) (new-status uint))
  (let
    (
      (suggestion (unwrap! (map-get? suggestions suggestion-id) err-not-found))
    )
    (asserts! (or (is-eq tx-sender contract-owner) (is-moderator tx-sender)) err-unauthorized)
    (asserts! (is-valid-status new-status) err-invalid-status)
    (map-set suggestions suggestion-id
      (merge suggestion {
        status: new-status,
        updated-at: stacks-block-height
      })
    )
    (ok true)
  )
)

(define-public (close-suggestion (suggestion-id uint))
  (let
    (
      (suggestion (unwrap! (map-get? suggestions suggestion-id) err-not-found))
    )
    (asserts! (or (is-eq tx-sender contract-owner) (is-moderator tx-sender)) err-unauthorized)
    (map-set suggestions suggestion-id
      (merge suggestion {
        is-active: false,
        updated-at: stacks-block-height
      })
    )
    (ok true)
  )
)

(define-public (set-suggestion-priority (suggestion-id uint) (new-priority uint))
  (let
    (
      (suggestion (unwrap! (map-get? suggestions suggestion-id) err-not-found))
    )
    (asserts! (or (is-eq tx-sender contract-owner) (is-moderator tx-sender)) err-unauthorized)
    (asserts! (is-valid-priority new-priority) err-invalid-priority)
    (map-set suggestions suggestion-id
      (merge suggestion {
        priority: new-priority,
        updated-at: stacks-block-height
      })
    )
    (ok true)
  )
)

(define-public (add-moderator (moderator principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set moderators moderator {
      is-moderator: true,
      added-at: stacks-block-height
    })
    (var-set moderator-count (+ (var-get moderator-count) u1))
    (ok true)
  )
)

(define-public (remove-moderator (moderator principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set moderators moderator {
      is-moderator: false,
      added-at: stacks-block-height
    })
    (var-set moderator-count (- (var-get moderator-count) u1))
    (ok true)
  )
)

(define-read-only (get-suggestion (suggestion-id uint))
  (map-get? suggestions suggestion-id)
)

(define-read-only (get-suggestion-status (suggestion-id uint))
  (match (map-get? suggestions suggestion-id)
    suggestion (ok (get status suggestion))
    err-not-found
  )
)

(define-read-only (get-suggestion-votes (suggestion-id uint))
  (match (map-get? suggestions suggestion-id)
    suggestion (ok {
      upvotes: (get upvotes suggestion),
      downvotes: (get downvotes suggestion)
    })
    err-not-found
  )
)

(define-read-only (has-voted (suggestion-id uint) (voter principal))
  (is-some (map-get? suggestion-votes { suggestion-id: suggestion-id, voter: voter }))
)

(define-read-only (get-user-vote (suggestion-id uint) (voter principal))
  (map-get? suggestion-votes { suggestion-id: suggestion-id, voter: voter })
)

(define-read-only (get-user-statistics (user principal))
  (default-to
    { suggestions-submitted: u0, votes-cast: u0, last-activity: u0 }
    (map-get? user-stats user)
  )
)

(define-read-only (get-total-suggestions)
  (ok (var-get total-suggestions))
)

(define-read-only (get-suggestion-counter)
  (ok (var-get suggestion-counter))
)

(define-read-only (check-moderator (user principal))
  (ok (is-moderator user))
)

(define-read-only (get-moderator-count)
  (ok (var-get moderator-count))
)

(define-read-only (get-contract-owner)
  (ok contract-owner)
)

(define-read-only (get-suggestion-priority (suggestion-id uint))
  (match (map-get? suggestions suggestion-id)
    suggestion (ok (get priority suggestion))
    err-not-found
  )
)
