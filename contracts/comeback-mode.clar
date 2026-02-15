;; comeback-mode.clar
;; Provides gentle restart flow after missed days

(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-not-found (err u201))
(define-constant err-already-active (err u202))
(define-constant err-unauthorized (err u203))
(define-constant err-invalid-streak (err u204))
(define-constant err-grace-expired (err u205))
(define-constant err-no-recovery (err u206))
(define-constant grace-period-blocks u432)

(define-data-var next-streak-id uint u1)
(define-data-var total-streaks uint u0)
(define-data-var total-recoveries uint u0)
(define-data-var active-comeback-users uint u0)

(define-map user-streaks
  { owner: principal, streak-id: uint }
  {
    habit-name: (string-ascii 50),
    current-count: uint,
    longest-count: uint,
    started-at: uint,
    last-activity: uint,
    is-active: bool,
    missed-count: uint,
    total-completions: uint
  }
)

(define-map grace-periods
  { owner: principal, streak-id: uint }
  {
    activated-at: uint,
    expires-at: uint,
    original-streak: uint,
    is-active: bool,
    used-count: uint
  }
)

(define-map comeback-sessions
  { owner: principal, session-id: uint }
  {
    streak-id: uint,
    started-at: uint,
    completed-at: uint,
    progress-steps: uint,
    milestone-reached: uint,
    motivational-message: (string-ascii 100),
    is-completed: bool
  }
)

(define-map recovery-options
  { owner: principal, streak-id: uint }
  {
    can-preserve-partial: bool,
    preserved-percentage: uint,
    grace-available: bool,
    suggested-restart-date: uint,
    motivational-boost: uint
  }
)

(define-map comeback-stats
  { owner: principal }
  {
    total-comebacks: uint,
    successful-recoveries: uint,
    grace-periods-used: uint,
    longest-recovery-streak: uint,
    last-comeback: uint,
    resilience-score: uint
  }
)

(define-map milestones
  { owner: principal, milestone-id: uint }
  {
    streak-id: uint,
    milestone-type: (string-ascii 30),
    achieved-at: uint,
    streak-length: uint,
    reward-message: (string-ascii 100)
  }
)

(define-public (create-streak (habit-name (string-ascii 50)))
  (let
    (
      (streak-id (var-get next-streak-id))
      (current-stats (default-to
        { total-comebacks: u0, successful-recoveries: u0, grace-periods-used: u0, 
          longest-recovery-streak: u0, last-comeback: u0, resilience-score: u100 }
        (map-get? comeback-stats { owner: tx-sender })
      ))
    )
    (map-set user-streaks
      { owner: tx-sender, streak-id: streak-id }
      {
        habit-name: habit-name,
        current-count: u0,
        longest-count: u0,
        started-at: stacks-block-height,
        last-activity: stacks-block-height,
        is-active: true,
        missed-count: u0,
        total-completions: u0
      }
    )
    
    (map-set recovery-options
      { owner: tx-sender, streak-id: streak-id }
      {
        can-preserve-partial: true,
        preserved-percentage: u50,
        grace-available: true,
        suggested-restart-date: stacks-block-height,
        motivational-boost: u10
      }
    )
    
    (var-set next-streak-id (+ streak-id u1))
    (var-set total-streaks (+ (var-get total-streaks) u1))
    (ok streak-id)
  )
)

(define-public (complete-streak-day (streak-id uint))
  (let
    (
      (streak (unwrap! (map-get? user-streaks { owner: tx-sender, streak-id: streak-id }) err-not-found))
      (new-count (+ (get current-count streak) u1))
      (new-longest (if (> new-count (get longest-count streak)) new-count (get longest-count streak)))
    )
    (asserts! (get is-active streak) err-not-found)
    
    (map-set user-streaks
      { owner: tx-sender, streak-id: streak-id }
      (merge streak {
        current-count: new-count,
        longest-count: new-longest,
        last-activity: stacks-block-height,
        total-completions: (+ (get total-completions streak) u1)
      })
    )
    
    
    (ok new-count)
  )
)

(define-public (activate-grace-period (streak-id uint))
  (let
    (
      (streak (unwrap! (map-get? user-streaks { owner: tx-sender, streak-id: streak-id }) err-not-found))
      (recovery (unwrap! (map-get? recovery-options { owner: tx-sender, streak-id: streak-id }) err-not-found))
      (current-stats (default-to
        { total-comebacks: u0, successful-recoveries: u0, grace-periods-used: u0, 
          longest-recovery-streak: u0, last-comeback: u0, resilience-score: u100 }
        (map-get? comeback-stats { owner: tx-sender })
      ))
    )
    (asserts! (get grace-available recovery) err-no-recovery)
    
    (map-set grace-periods
      { owner: tx-sender, streak-id: streak-id }
      {
        activated-at: stacks-block-height,
        expires-at: (+ stacks-block-height grace-period-blocks),
        original-streak: (get current-count streak),
        is-active: true,
        used-count: u1
      }
    )
    
    (map-set comeback-stats
      { owner: tx-sender }
      (merge current-stats {
        grace-periods-used: (+ (get grace-periods-used current-stats) u1),
        last-comeback: stacks-block-height
      })
    )
    
    (var-set active-comeback-users (+ (var-get active-comeback-users) u1))
    (ok true)
  )
)

(define-public (start-comeback-session (streak-id uint) (session-id uint))
  (let
    (
      (streak (unwrap! (map-get? user-streaks { owner: tx-sender, streak-id: streak-id }) err-not-found))
      (current-stats (default-to
        { total-comebacks: u0, successful-recoveries: u0, grace-periods-used: u0, 
          longest-recovery-streak: u0, last-comeback: u0, resilience-score: u100 }
        (map-get? comeback-stats { owner: tx-sender })
      ))
    )
    (map-set comeback-sessions
      { owner: tx-sender, session-id: session-id }
      {
        streak-id: streak-id,
        started-at: stacks-block-height,
        completed-at: u0,
        progress-steps: u0,
        milestone-reached: u0,
        motivational-message: "Welcome back! Every journey begins with a single step.",
        is-completed: false
      }
    )
    
    (map-set user-streaks
      { owner: tx-sender, streak-id: streak-id }
      (merge streak {
        current-count: u0,
        last-activity: stacks-block-height,
        is-active: true,
        missed-count: (+ (get missed-count streak) u1)
      })
    )
    
    (map-set comeback-stats
      { owner: tx-sender }
      (merge current-stats {
        total-comebacks: (+ (get total-comebacks current-stats) u1),
        last-comeback: stacks-block-height
      })
    )
    
    (ok true)
  )
)

(define-public (preserve-partial-streak (streak-id uint) (preserve-percentage uint))
  (let
    (
      (streak (unwrap! (map-get? user-streaks { owner: tx-sender, streak-id: streak-id }) err-not-found))
      (recovery (unwrap! (map-get? recovery-options { owner: tx-sender, streak-id: streak-id }) err-not-found))
      (preserved-count (/ (* (get current-count streak) preserve-percentage) u100))
    )
    (asserts! (get can-preserve-partial recovery) err-no-recovery)
    (asserts! (<= preserve-percentage u50) err-invalid-streak)
    
    (map-set user-streaks
      { owner: tx-sender, streak-id: streak-id }
      (merge streak {
        current-count: preserved-count,
        last-activity: stacks-block-height
      })
    )
    
    (var-set total-recoveries (+ (var-get total-recoveries) u1))
    (ok preserved-count)
  )
)

(define-public (complete-comeback-session (session-id uint))
  (let
    (
      (session (unwrap! (map-get? comeback-sessions { owner: tx-sender, session-id: session-id }) err-not-found))
      (current-stats (unwrap! (map-get? comeback-stats { owner: tx-sender }) err-not-found))
    )
    (asserts! (not (get is-completed session)) err-already-active)
    
    (map-set comeback-sessions
      { owner: tx-sender, session-id: session-id }
      (merge session {
        completed-at: stacks-block-height,
        is-completed: true
      })
    )
    
    (map-set comeback-stats
      { owner: tx-sender }
      (merge current-stats {
        successful-recoveries: (+ (get successful-recoveries current-stats) u1),
        resilience-score: (calculate-resilience-score 
          (+ (get successful-recoveries current-stats) u1)
          (get total-comebacks current-stats)
        )
      })
    )
    
    (var-set active-comeback-users (- (var-get active-comeback-users) u1))
    (ok true)
  )
)

(define-read-only (get-streak (owner principal) (streak-id uint))
  (ok (unwrap! (map-get? user-streaks { owner: owner, streak-id: streak-id }) err-not-found))
)

(define-read-only (get-grace-period (owner principal) (streak-id uint))
  (ok (map-get? grace-periods { owner: owner, streak-id: streak-id }))
)

(define-read-only (get-comeback-session (owner principal) (session-id uint))
  (ok (map-get? comeback-sessions { owner: owner, session-id: session-id }))
)

(define-read-only (get-recovery-options (owner principal) (streak-id uint))
  (ok (unwrap! (map-get? recovery-options { owner: owner, streak-id: streak-id }) err-not-found))
)

(define-read-only (get-comeback-stats (owner principal))
  (ok (map-get? comeback-stats { owner: owner }))
)

(define-read-only (get-total-recoveries)
  (ok (var-get total-recoveries))
)

(define-read-only (get-active-comeback-users)
  (ok (var-get active-comeback-users))
)

(define-private (is-milestone (count uint))
  (or 
    (is-eq count u7)
    (is-eq count u14)
    (is-eq count u30)
    (is-eq count u60)
    (is-eq count u90)
    (is-eq count u180)
    (is-eq count u365)
  )
)

(define-private (record-milestone (streak-id uint) (streak-length uint))
  (let
    (
      (milestone-id (get-next-milestone-id tx-sender))
    )
    (map-set milestones
      { owner: tx-sender, milestone-id: milestone-id }
      {
        streak-id: streak-id,
        milestone-type: (get-milestone-type streak-length),
        achieved-at: stacks-block-height,
        streak-length: streak-length,
        reward-message: (get-milestone-message streak-length)
      }
    )
    (ok true)
  )
)

(define-private (calculate-resilience-score (successful uint) (total uint))
  (if (is-eq total u0)
    u100
    (/ (* successful u100) total)
  )
)

(define-private (get-milestone-type (length uint))
  (if (is-eq length u7)
    "First Week"
    (if (is-eq length u30)
      "One Month"
      (if (is-eq length u90)
        "Three Months"
        "Major Milestone"
      )
    )
  )
)

(define-private (get-milestone-message (length uint))
  (if (is-eq length u7)
    "Amazing! You have completed your first week!"
    (if (is-eq length u30)
      "Incredible! One month of consistency!"
      "You are unstoppable! Keep going!"
    )
  )
)

(define-private (get-next-milestone-id (owner principal))
  u1
)