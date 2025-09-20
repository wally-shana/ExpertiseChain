
;; title: ExpertiseChain
;; version: 1.0.0
;; summary: A peer-driven system for professional endorsements and capability verification
;; description: ExpertiseChain enables professionals to register, declare skills, and receive endorsements from peers, creating a transparent and verifiable network of expertise.

;; Error codes
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-USER-NOT-FOUND (err u101))
(define-constant ERR-SKILL-NOT-FOUND (err u102))
(define-constant ERR-ALREADY-ENDORSED (err u103))
(define-constant ERR-CANNOT-ENDORSE-SELF (err u104))
(define-constant ERR-USER-ALREADY-EXISTS (err u105))
(define-constant ERR-INVALID-SKILL-LEVEL (err u106))

;; Data Variables
(define-data-var total-users uint u0)
(define-data-var total-endorsements uint u0)

;; Data Maps

;; User profiles
(define-map users
  { user: principal }
  {
    name: (string-ascii 50),
    bio: (string-ascii 200),
    registered-at: uint,
    total-endorsements-received: uint,
    total-endorsements-given: uint
  }
)

;; User skills with self-declared proficiency levels
(define-map user-skills
  { user: principal, skill-id: uint }
  {
    skill-name: (string-ascii 50),
    proficiency-level: uint, ;; 1-5 scale (1=Beginner, 5=Expert)
    declared-at: uint,
    endorsement-count: uint
  }
)

;; Endorsements between users for specific skills
(define-map endorsements
  { endorser: principal, endorsed: principal, skill-id: uint }
  {
    endorsement-id: uint,
    rating: uint, ;; 1-5 scale
    comment: (string-ascii 200),
    endorsed-at: uint
  }
)

;; Skill definitions
(define-map skills
  { skill-id: uint }
  {
    name: (string-ascii 50),
    category: (string-ascii 30),
    created-by: principal,
    created-at: uint
  }
)

;; Counters
(define-data-var next-skill-id uint u1)
(define-data-var next-endorsement-id uint u1)

;; Public Functions

;; Register a new user
(define-public (register-user (name (string-ascii 50)) (bio (string-ascii 200)))
  (let
    (
      (user-principal tx-sender)
    )
    (asserts! (is-none (map-get? users { user: user-principal })) ERR-USER-ALREADY-EXISTS)
    (map-set users
      { user: user-principal }
      {
        name: name,
        bio: bio,
        registered-at: block-height,
        total-endorsements-received: u0,
        total-endorsements-given: u0
      }
    )
    (var-set total-users (+ (var-get total-users) u1))
    (ok true)
  )
)

;; Update user profile
(define-public (update-profile (name (string-ascii 50)) (bio (string-ascii 200)))
  (let
    (
      (user-principal tx-sender)
      (current-user (unwrap! (map-get? users { user: user-principal }) ERR-USER-NOT-FOUND))
    )
    (map-set users
      { user: user-principal }
      (merge current-user { name: name, bio: bio })
    )
    (ok true)
  )
)

;; Create a new skill category
(define-public (create-skill (name (string-ascii 50)) (category (string-ascii 30)))
  (let
    (
      (skill-id (var-get next-skill-id))
    )
    (map-set skills
      { skill-id: skill-id }
      {
        name: name,
        category: category,
        created-by: tx-sender,
        created-at: block-height
      }
    )
    (var-set next-skill-id (+ skill-id u1))
    (ok skill-id)
  )
)

;; Declare a skill with proficiency level
(define-public (declare-skill (skill-id uint) (skill-name (string-ascii 50)) (proficiency-level uint))
  (let
    (
      (user-principal tx-sender)
    )
    (asserts! (is-some (map-get? users { user: user-principal })) ERR-USER-NOT-FOUND)
    (asserts! (and (>= proficiency-level u1) (<= proficiency-level u5)) ERR-INVALID-SKILL-LEVEL)
    (map-set user-skills
      { user: user-principal, skill-id: skill-id }
      {
        skill-name: skill-name,
        proficiency-level: proficiency-level,
        declared-at: block-height,
        endorsement-count: u0
      }
    )
    (ok true)
  )
)

;; Endorse another user's skill
(define-public (endorse-skill (endorsed-user principal) (skill-id uint) (rating uint) (comment (string-ascii 200)))
  (let
    (
      (endorser tx-sender)
      (endorsement-id (var-get next-endorsement-id))
      (endorsed-user-data (unwrap! (map-get? users { user: endorsed-user }) ERR-USER-NOT-FOUND))
      (endorser-data (unwrap! (map-get? users { user: endorser }) ERR-USER-NOT-FOUND))
      (user-skill (unwrap! (map-get? user-skills { user: endorsed-user, skill-id: skill-id }) ERR-SKILL-NOT-FOUND))
    )
    (asserts! (not (is-eq endorser endorsed-user)) ERR-CANNOT-ENDORSE-SELF)
    (asserts! (and (>= rating u1) (<= rating u5)) ERR-INVALID-SKILL-LEVEL)
    (asserts! (is-none (map-get? endorsements { endorser: endorser, endorsed: endorsed-user, skill-id: skill-id })) ERR-ALREADY-ENDORSED)

    ;; Create the endorsement
    (map-set endorsements
      { endorser: endorser, endorsed: endorsed-user, skill-id: skill-id }
      {
        endorsement-id: endorsement-id,
        rating: rating,
        comment: comment,
        endorsed-at: block-height
      }
    )

    ;; Update counters
    (map-set user-skills
      { user: endorsed-user, skill-id: skill-id }
      (merge user-skill { endorsement-count: (+ (get endorsement-count user-skill) u1) })
    )

    ;; Update user stats
    (map-set users
      { user: endorsed-user }
      (merge endorsed-user-data { total-endorsements-received: (+ (get total-endorsements-received endorsed-user-data) u1) })
    )

    (map-set users
      { user: endorser }
      (merge endorser-data { total-endorsements-given: (+ (get total-endorsements-given endorser-data) u1) })
    )

    (var-set next-endorsement-id (+ endorsement-id u1))
    (var-set total-endorsements (+ (var-get total-endorsements) u1))
    (ok endorsement-id)
  )
)

;; Read-only Functions

;; Get user profile
(define-read-only (get-user (user principal))
  (map-get? users { user: user })
)

;; Get user's skill
(define-read-only (get-user-skill (user principal) (skill-id uint))
  (map-get? user-skills { user: user, skill-id: skill-id })
)

;; Get endorsement details
(define-read-only (get-endorsement (endorser principal) (endorsed principal) (skill-id uint))
  (map-get? endorsements { endorser: endorser, endorsed: endorsed, skill-id: skill-id })
)

;; Get skill definition
(define-read-only (get-skill (skill-id uint))
  (map-get? skills { skill-id: skill-id })
)

;; Get platform statistics
(define-read-only (get-platform-stats)
  {
    total-users: (var-get total-users),
    total-endorsements: (var-get total-endorsements),
    next-skill-id: (var-get next-skill-id),
    next-endorsement-id: (var-get next-endorsement-id)
  }
)

;; Check if user has been endorsed for a skill by a specific endorser
(define-read-only (has-endorsement (endorser principal) (endorsed principal) (skill-id uint))
  (is-some (map-get? endorsements { endorser: endorser, endorsed: endorsed, skill-id: skill-id }))
)

;; Verify if a user is registered
(define-read-only (is-registered (user principal))
  (is-some (map-get? users { user: user }))
)

;; Get average rating for a user's skill (simplified version - returns endorsement count for now)
;; Note: In a more advanced version, this would calculate actual averages
(define-read-only (get-skill-reputation (user principal) (skill-id uint))
  (match (map-get? user-skills { user: user, skill-id: skill-id })
    user-skill (ok {
      skill-name: (get skill-name user-skill),
      proficiency-level: (get proficiency-level user-skill),
      endorsement-count: (get endorsement-count user-skill),
      declared-at: (get declared-at user-skill)
    })
    ERR-SKILL-NOT-FOUND
  )
)
