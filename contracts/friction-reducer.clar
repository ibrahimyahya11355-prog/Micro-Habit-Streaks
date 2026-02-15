;; friction-reducer.clar
;; Pre-fills common habits at optimal times

(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-time (err u104))
(define-constant err-invalid-input (err u105))

(define-data-var next-template-id uint u1)
(define-data-var next-habit-id uint u1)
(define-data-var total-templates uint u0)
(define-data-var total-habits uint u0)

(define-map habit-templates
  { template-id: uint }
  {
    name: (string-ascii 50),
    description: (string-ascii 200),
    suggested-time: uint,
    category: (string-ascii 30),
    difficulty: uint,
    created-by: principal,
    created-at: uint,
    usage-count: uint,
    is-active: bool
  }
)

(define-map user-habits
  { owner: principal, habit-id: uint }
  {
    template-id: uint,
    custom-name: (string-ascii 50),
    preferred-time: uint,
    created-at: uint,
    last-logged-at: uint,
    total-logs: uint,
    is-active: bool
  }
)

(define-map habit-logs
  { owner: principal, habit-id: uint, log-date: uint }
  {
    completed-at: uint,
    time-of-day: uint,
    notes: (string-ascii 100)
  }
)

(define-map user-stats
  { owner: principal }
  {
    total-habits: uint,
    total-logs: uint,
    favorite-time: uint,
    most-active-category: (string-ascii 30),
    last-activity: uint
  }
)

(define-map time-patterns
  { owner: principal, hour: uint }
  {
    completion-count: uint,
    success-rate: uint
  }
)

(define-public (create-template (name (string-ascii 50)) (description (string-ascii 200)) 
                                (suggested-time uint) (category (string-ascii 30)) (difficulty uint))
  (let
    (
      (template-id (var-get next-template-id))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (and (> difficulty u0) (<= difficulty u5)) err-invalid-input)
    (asserts! (< suggested-time u24) err-invalid-time)
    
    (map-set habit-templates
      { template-id: template-id }
      {
        name: name,
        description: description,
        suggested-time: suggested-time,
        category: category,
        difficulty: difficulty,
        created-by: tx-sender,
        created-at: stacks-block-height,
        usage-count: u0,
        is-active: true
      }
    )
    
    (var-set next-template-id (+ template-id u1))
    (var-set total-templates (+ (var-get total-templates) u1))
    (ok template-id)
  )
)

(define-public (create-habit-from-template (template-id uint) (custom-name (string-ascii 50)) (preferred-time uint))
  (let
    (
      (habit-id (var-get next-habit-id))
      (template (unwrap! (map-get? habit-templates { template-id: template-id }) err-not-found))
      (current-stats (default-to 
        { total-habits: u0, total-logs: u0, favorite-time: u9, most-active-category: "", last-activity: u0 }
        (map-get? user-stats { owner: tx-sender })
      ))
    )
    (asserts! (get is-active template) err-not-found)
    (asserts! (< preferred-time u24) err-invalid-time)
    
    (map-set user-habits
      { owner: tx-sender, habit-id: habit-id }
      {
        template-id: template-id,
        custom-name: custom-name,
        preferred-time: preferred-time,
        created-at: stacks-block-height,
        last-logged-at: u0,
        total-logs: u0,
        is-active: true
      }
    )
    
    (map-set habit-templates
      { template-id: template-id }
      (merge template { usage-count: (+ (get usage-count template) u1) })
    )
    
    (map-set user-stats
      { owner: tx-sender }
      (merge current-stats { 
        total-habits: (+ (get total-habits current-stats) u1),
        last-activity: stacks-block-height
      })
    )
    
    (var-set next-habit-id (+ habit-id u1))
    (var-set total-habits (+ (var-get total-habits) u1))
    (ok habit-id)
  )
)

(define-public (quick-log-habit (habit-id uint) (time-of-day uint) (notes (string-ascii 100)))
  (let
    (
      (habit (unwrap! (map-get? user-habits { owner: tx-sender, habit-id: habit-id }) err-not-found))
      (log-date (/ stacks-block-height u144))
      (current-stats (unwrap! (map-get? user-stats { owner: tx-sender }) err-not-found))
      (time-pattern (default-to { completion-count: u0, success-rate: u0 }
        (map-get? time-patterns { owner: tx-sender, hour: time-of-day })
      ))
    )
    (asserts! (get is-active habit) err-not-found)
    (asserts! (< time-of-day u24) err-invalid-time)
    
    (map-set habit-logs
      { owner: tx-sender, habit-id: habit-id, log-date: log-date }
      {
        completed-at: stacks-block-height,
        time-of-day: time-of-day,
        notes: notes
      }
    )
    
    (map-set user-habits
      { owner: tx-sender, habit-id: habit-id }
      (merge habit {
        last-logged-at: stacks-block-height,
        total-logs: (+ (get total-logs habit) u1)
      })
    )
    
    (map-set user-stats
      { owner: tx-sender }
      (merge current-stats {
        total-logs: (+ (get total-logs current-stats) u1),
        last-activity: stacks-block-height
      })
    )
    
    (map-set time-patterns
      { owner: tx-sender, hour: time-of-day }
      {
        completion-count: (+ (get completion-count time-pattern) u1),
        success-rate: (calculate-success-rate (+ (get completion-count time-pattern) u1))
      }
    )
    
    (ok true)
  )
)

(define-public (deactivate-habit (habit-id uint))
  (let
    (
      (habit (unwrap! (map-get? user-habits { owner: tx-sender, habit-id: habit-id }) err-not-found))
    )
    (map-set user-habits
      { owner: tx-sender, habit-id: habit-id }
      (merge habit { is-active: false })
    )
    (ok true)
  )
)

(define-public (reactivate-habit (habit-id uint))
  (let
    (
      (habit (unwrap! (map-get? user-habits { owner: tx-sender, habit-id: habit-id }) err-not-found))
    )
    (map-set user-habits
      { owner: tx-sender, habit-id: habit-id }
      (merge habit { is-active: true })
    )
    (ok true)
  )
)

(define-public (update-preferred-time (habit-id uint) (new-time uint))
  (let
    (
      (habit (unwrap! (map-get? user-habits { owner: tx-sender, habit-id: habit-id }) err-not-found))
    )
    (asserts! (< new-time u24) err-invalid-time)
    (map-set user-habits
      { owner: tx-sender, habit-id: habit-id }
      (merge habit { preferred-time: new-time })
    )
    (ok true)
  )
)

(define-read-only (get-template (template-id uint))
  (ok (unwrap! (map-get? habit-templates { template-id: template-id }) err-not-found))
)

(define-read-only (get-habit (owner principal) (habit-id uint))
  (ok (unwrap! (map-get? user-habits { owner: owner, habit-id: habit-id }) err-not-found))
)

(define-read-only (get-habit-log (owner principal) (habit-id uint) (log-date uint))
  (ok (unwrap! (map-get? habit-logs { owner: owner, habit-id: habit-id, log-date: log-date }) err-not-found))
)

(define-read-only (get-user-stats (owner principal))
  (ok (unwrap! (map-get? user-stats { owner: owner }) err-not-found))
)

(define-read-only (get-time-pattern (owner principal) (hour uint))
  (ok (map-get? time-patterns { owner: owner, hour: hour }))
)

(define-read-only (get-total-templates)
  (ok (var-get total-templates))
)

(define-read-only (get-total-habits)
  (ok (var-get total-habits))
)

(define-private (calculate-success-rate (completion-count uint))
  (if (> completion-count u10)
    u90
    (if (> completion-count u5)
      u75
      (if (> completion-count u2)
        u50
        u25
      )
    )
  )
)

(define-read-only (get-optimal-time-suggestion (owner principal))
  (let
    (
      (stats (map-get? user-stats { owner: owner }))
    )
    (ok (match stats
      user-data (get favorite-time user-data)
      u9
    ))
  )
)