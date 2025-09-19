# DEX Workspace: Token Exchange Platform

A decentralized token exchange built on the Stacks blockchain, enabling secure and efficient peer-to-peer token trading with advanced order management.

## Overview

DEX Workspace provides a robust, blockchain-powered token exchange mechanism that allows users to:

- Create buy and sell orders
- Execute trades securely
- Manage token exchange transactions
- Maintain transparent order histories

## Architecture

The system is built around a single smart contract managing token orders, trade execution, and order lifecycle.

```mermaid
graph TD
    A[Trader] -->|Create Order| B[Order Management]
    A -->|Execute Trade| C[Token Exchange]
    B -->|Track Orders| D[Order Registry]
    C -->|Validate Trade| E[Trade Execution]
    D -->|Provide Order Details| C
```

### Core Components

1. **Order Management**: Create, cancel, and track token orders
2. **Trade Execution**: Match and execute token trades
3. **Order Registry**: Maintain order status and details

## Contract Documentation

### Order Types

- `ORDER-TYPE-BUY (u1)`: Buy order
- `ORDER-TYPE-SELL (u2)`: Sell order

### Order Status

- `ORDER-STATUS-OPEN (u1)`: Active order
- `ORDER-STATUS-FILLED (u2)`: Completed order
- `ORDER-STATUS-CANCELLED (u3)`: Cancelled order

## Getting Started

### Prerequisites

- Clarinet
- Stacks wallet
- Node.js environment

### Basic Usage

1. Create a buy order:
```clarity
(contract-call? .token-exchange create-order 
    u1  ;; Buy order type
    "STX" ;; Base token
    "USDA" ;; Quote token
    u1000 ;; Amount
    u10   ;; Price
)
```

2. Create a sell order:
```clarity
(contract-call? .token-exchange create-order 
    u2  ;; Sell order type
    "STX" ;; Base token
    "USDA" ;; Quote token
    u500  ;; Amount
    u11   ;; Price
)
```

3. Execute a trade:
```clarity
(contract-call? .token-exchange execute-trade 
    "buyorder123" 
    "sellorder456" 
    "STXUSDA"
)
```

## Function Reference

### Order Management

```clarity
(create-order 
    (order-type uint)
    (base-token (string-ascii 64))
    (quote-token (string-ascii 64))
    (amount uint)
    (price uint))
```
Creates a new token order.

```clarity
(cancel-order 
    (order-id (string-ascii 64))
    (token-pair (string-ascii 64)))
```
Cancels an existing order.

### Trade Execution

```clarity
(execute-trade
    (buyer-order-id (string-ascii 64))
    (seller-order-id (string-ascii 64))
    (token-pair (string-ascii 64)))
```
Executes a trade between matching buy and sell orders.

## Development

### Testing

1. Clone the repository
2. Install dependencies
3. Run tests:
```bash
clarinet test
```

### Local Development

1. Start Clarinet console:
```bash
clarinet console
```

2. Deploy contract:
```bash
clarinet deploy
```

## Security Considerations

### Trade Mechanism
- Orders are validated before creation
- Trades require matching order types
- Order statuses prevent duplicate executions

### Transaction Safety
- Each order is uniquely identified
- Trade execution follows strict validation rules
- Transparent order tracking

### Limitations
- Basic trade matching logic
- No advanced trading features like limit orders
- Requires additional token contract integration