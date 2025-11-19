;; title: pecoin
;; version: 1.0.0
;; summary: Simple fungible token for the pecoin project
;; description: 
;;   A minimal fungible token implementation built with Clarity and Clarinet.
;;   The contract-owner (deployer) can mint new tokens and any holder can
;;   transfer or burn their own tokens.

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Constants & metadata
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

(define-constant TOKEN-NAME "Pecoin")
(define-constant TOKEN-SYMBOL "PEC")
(define-constant TOKEN-DECIMALS u6) ;; 6 decimal places (e.g. 1 PEC = 1_000_000 units)

;; Error codes
(define-constant ERR-NOT-AUTHORIZED u100)
(define-constant ERR-INSUFFICIENT-BALANCE u101)
(define-constant ERR-INVALID-AMOUNT u102)
(define-constant ERR-OWNER-NOT-SET u103)
(define-constant ERR-OWNER-ALREADY-SET u104)

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Storage
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;; Total number of tokens in existence (in base units)
(define-data-var total-supply uint u0)

;; Optional owner / administrator of the token (set once via `set-owner`)
(define-data-var owner (optional principal) none)

;; Mapping of balances per principal
(define-map balances principal uint)

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Read-only functions
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

(define-read-only (get-name)
  (ok TOKEN-NAME))

(define-read-only (get-symbol)
  (ok TOKEN-SYMBOL))

(define-read-only (get-decimals)
  (ok TOKEN-DECIMALS))

(define-read-only (get-total-supply)
  (ok (var-get total-supply)))

(define-read-only (get-balance (who principal))
  (ok (default-to u0 (map-get? balances who))))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Public functions
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;; Set the contract owner once. After this is called successfully, the
;; `mint` function will only be callable by this principal.
(define-public (set-owner)
  (if (is-some (var-get owner))
      (err ERR-OWNER-ALREADY-SET)
      (begin
        (var-set owner (some tx-sender))
        (ok true))))

;; Transfer tokens from the tx-sender to the recipient
;; Returns (ok true) on success or (err <code>) on failure
(define-public (transfer (recipient principal) (amount uint))
  (if (is-eq amount u0)
      (err ERR-INVALID-AMOUNT)
      (let
        ((sender tx-sender)
         (sender-balance (default-to u0 (map-get? balances sender))))
        (if (< sender-balance amount)
            (err ERR-INSUFFICIENT-BALANCE)
            (begin
              (map-set balances sender (- sender-balance amount))
              (let
                ((recipient-balance (default-to u0 (map-get? balances recipient))))
                (map-set balances recipient (+ recipient-balance amount))
                (ok true)))))))

;; Mint new tokens to a recipient.
;; Only the configured owner can mint. The owner must be set via `set-owner`.
(define-public (mint (recipient principal) (amount uint))
  (let ((maybe-owner (var-get owner)))
    (if (is-none maybe-owner)
        (err ERR-OWNER-NOT-SET)
        (let ((owner-principal (unwrap-panic maybe-owner)))
          (if (not (is-eq tx-sender owner-principal))
              (err ERR-NOT-AUTHORIZED)
              (if (is-eq amount u0)
                  (err ERR-INVALID-AMOUNT)
                  (let
                    ((current (default-to u0 (map-get? balances recipient)))
                     (supply (var-get total-supply)))
                    (map-set balances recipient (+ current amount))
                    (var-set total-supply (+ supply amount))
                    (ok true))))))))

;; Burn tokens from the tx-sender's balance, reducing total supply.
(define-public (burn (amount uint))
  (if (is-eq amount u0)
      (err ERR-INVALID-AMOUNT)
      (let
        ((sender tx-sender)
         (sender-balance (default-to u0 (map-get? balances sender)))
         (supply (var-get total-supply)))
        (if (< sender-balance amount)
            (err ERR-INSUFFICIENT-BALANCE)
            (begin
              (map-set balances sender (- sender-balance amount))
              (var-set total-supply (- supply amount))
              (ok true))))))
