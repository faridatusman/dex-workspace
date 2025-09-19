;; DEX Token Exchange Contract
;; This smart contract implements a decentralized token exchange mechanism on the Stacks blockchain.
;; It enables users to trade tokens with minimal friction, advanced order types, and secure transaction handling.

;; Error Codes
(define-constant ERR-INSUFFICIENT-BALANCE (err u100))
(define-constant ERR-INVALID-ORDER (err u101))
(define-constant ERR-ORDER-NOT-FOUND (err u102))
(define-constant ERR-UNAUTHORIZED (err u103))
(define-constant ERR-TRADE-FAILED (err u104))

;; Order Types
(define-constant ORDER-TYPE-BUY u1)
(define-constant ORDER-TYPE-SELL u2)

;; Order Status
(define-constant ORDER-STATUS-OPEN u1)
(define-constant ORDER-STATUS-FILLED u2)
(define-constant ORDER-STATUS-CANCELLED u3)

;; Maps for Order Management
(define-map token-orders
  { 
    order-id: (string-ascii 64),
    token-pair: (string-ascii 64)
  }
  {
    owner: principal,
    order-type: uint,
    base-token: (string-ascii 64),
    quote-token: (string-ascii 64),
    amount: uint,
    price: uint,
    status: uint,
    timestamp: uint
  }
)

;; Private Functions

;; Validates order parameters
(define-private (validate-order
  (order-type uint)
  (amount uint)
  (price uint)
)
  (and 
    (or (is-eq order-type ORDER-TYPE-BUY) (is-eq order-type ORDER-TYPE-SELL))
    (> amount u0)
    (> price u0)
  )
)

;; Generates a unique order ID
(define-private (generate-order-id (owner principal) (timestamp uint))
  (concat 
    (concat 
      (principal-to-string owner) 
      (uint-to-string timestamp)
    )
    (sha256 (to-consensus-buff? { owner: owner, timestamp: timestamp }))
  )
)

;; Public Functions

;; Creates a new token order
(define-public (create-order
  (order-type uint)
  (base-token (string-ascii 64))
  (quote-token (string-ascii 64))
  (amount uint)
  (price uint)
)
  (let (
    (timestamp block-height)
    (order-id (generate-order-id tx-sender timestamp))
  )
    (if (validate-order order-type amount price)
      (begin
        (map-set token-orders 
          { 
            order-id: order-id, 
            token-pair: (concat base-token quote-token) 
          }
          {
            owner: tx-sender,
            order-type: order-type,
            base-token: base-token,
            quote-token: quote-token,
            amount: amount,
            price: price,
            status: ORDER-STATUS-OPEN,
            timestamp: timestamp
          }
        )
        (ok order-id)
      )
      (err ERR-INVALID-ORDER)
    )
  )
)

;; Cancels an existing order
(define-public (cancel-order 
  (order-id (string-ascii 64))
  (token-pair (string-ascii 64))
)
  (let (
    (order (map-get? token-orders { order-id: order-id, token-pair: token-pair }))
  )
    (match order
      existing-order
        (if (is-eq (get owner existing-order) tx-sender)
          (begin
            (map-set token-orders 
              { order-id: order-id, token-pair: token-pair }
              (merge existing-order { status: ORDER-STATUS-CANCELLED })
            )
            (ok true)
          )
          (err ERR-UNAUTHORIZED)
        )
      (err ERR-ORDER-NOT-FOUND)
    )
  )
)

;; Executes a trade between two orders
(define-public (execute-trade
  (buyer-order-id (string-ascii 64))
  (seller-order-id (string-ascii 64))
  (token-pair (string-ascii 64))
)
  (let (
    (buyer-order (map-get? token-orders { order-id: buyer-order-id, token-pair: token-pair }))
    (seller-order (map-get? token-orders { order-id: seller-order-id, token-pair: token-pair }))
  )
    (match buyer-order
      existing-buyer-order
        (match seller-order
          existing-seller-order
            (if (and 
                  (is-eq (get status existing-buyer-order) ORDER-STATUS-OPEN)
                  (is-eq (get status existing-seller-order) ORDER-STATUS-OPEN)
                )
              (begin
                ;; Update order statuses (mock trade execution)
                (map-set token-orders 
                  { order-id: buyer-order-id, token-pair: token-pair }
                  (merge existing-buyer-order { status: ORDER-STATUS-FILLED })
                )
                (map-set token-orders 
                  { order-id: seller-order-id, token-pair: token-pair }
                  (merge existing-seller-order { status: ORDER-STATUS-FILLED })
                )
                (ok true)
              )
              (err ERR-TRADE-FAILED)
            )
          (err ERR-ORDER-NOT-FOUND)
        )
      (err ERR-ORDER-NOT-FOUND)
    )
  )
)

;; Read-only Functions

;; Retrieves order details
(define-read-only (get-order-details 
  (order-id (string-ascii 64)) 
  (token-pair (string-ascii 64))
)
  (map-get? token-orders { order-id: order-id, token-pair: token-pair })
)

;; Utility Functions

;; Converts principal to string representation
(define-private (principal-to-string (user principal))
  (let ((user-string (unwrap-panic (contract-call? .sip010-token principal-to-string user))))
    user-string
  )
)

;; Converts uint to string
(define-private (uint-to-string (value uint))
  (unwrap-panic (to-string value))
)