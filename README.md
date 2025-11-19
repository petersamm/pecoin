# pecoin

A simple fungible token smart contract written in [Clarity](https://docs.stacks.co/write-smart-contracts/clarity-language) and managed with [Clarinet](https://github.com/hirosystems/clarinet).

The `pecoin` contract implements a minimal fungible token with:

- Configurable metadata (name, symbol, decimals)
- Trackable balances per principal
- `transfer` between principals
- `mint` restricted to the contract-owner (the deployer)
- `burn` to destroy tokens from the caller's balance

## Project structure

- `Clarinet.toml` – Clarinet project configuration
- `contracts/pecoin.clar` – main Clarity smart contract for Pecoin
- `tests/pecoin.test.ts` – placeholder for TypeScript/Clarinet tests
- `settings/` – Clarinet chain configuration files

## Requirements

- [Clarinet](https://github.com/hirosystems/clarinet) `>= 3.10.0`
- Node.js (LTS recommended) and npm (for running tests)

## Getting started

Clone this repository and run a basic contract check:

```bash
clarity path=null start=null
cd /home/anthony/Documents/GitHub/pecoin
clarinet check
```

Install JavaScript dependencies (for tests and tooling):

```bash
bash path=null start=null
cd /home/anthony/Documents/GitHub/pecoin
npm install
```

Run tests (once you add them under `tests/`):

```bash
bash path=null start=null
npm test
```

## Contract overview

The contract is defined in `contracts/pecoin.clar` and exposes the following
public and read-only entrypoints.

### Metadata

```clarity
clarity path=null start=null
(define-constant TOKEN-NAME "Pecoin")
(define-constant TOKEN-SYMBOL "PEC")
(define-constant TOKEN-DECIMALS u6)
```

- `TOKEN-NAME` – human-readable name
- `TOKEN-SYMBOL` – ticker symbol
- `TOKEN-DECIMALS` – number of decimal places (here `u6` means 1 PEC = 1_000_000 base units)

### Read-only functions

- `(get-name) -> (response (string-ascii 32) uint)`
- `(get-symbol) -> (response (string-ascii 32) uint)`
- `(get-decimals) -> (response uint uint)`
- `(get-total-supply) -> (response uint uint)`
- `(get-balance (who principal)) -> (response uint uint)`

### Public functions

#### `transfer`

```clarity
clarity path=null start=null
(define-public (transfer (recipient principal) (amount uint)) ...)
```

Moves `amount` of tokens from `tx-sender` to `recipient`.

- Returns `(ok true)` on success
- Fails with:
  - `(err u101)` – insufficient balance
  - `(err u102)` – invalid amount (zero)

#### `mint`

```clarity
clarity path=null start=null
(define-public (mint (recipient principal) (amount uint)) ...)
```

Mints `amount` of tokens to `recipient`.

- Can only be called by `contract-owner` (the deploying principal)
- Updates `total-supply` and the recipient's balance
- Fails with:
  - `(err u100)` – caller is not authorized
  - `(err u102)` – invalid amount (zero)

#### `burn`

```clarity
clarity path=null start=null
(define-public (burn (amount uint)) ...)
```

Burns `amount` of tokens from the caller's balance, reducing `total-supply`.

- Returns `(ok true)` on success
- Fails with:
  - `(err u101)` – insufficient balance
  - `(err u102)` – invalid amount (zero)

## Running `clarinet check`

From the project root:

```bash
bash path=null start=null
cd /home/anthony/Documents/GitHub/pecoin
clarinet check
```

This parses and type-checks all contracts under `contracts/` and reports any
syntax or analysis errors.

## Using the contract via Clarinet console

You can interact with the contract locally using the Clarinet REPL:

```bash
bash path=null start=null
cd /home/anthony/Documents/GitHub/pecoin
clarinet console
```

Inside the console, you can call functions like:

```clarity
clarity path=null start=null
(contract-call? .pecoin mint 'ST1...  u1000)
(contract-call? .pecoin transfer 'ST1... u100)
(contract-call? .pecoin get-balance 'ST1...)
(contract-call? .pecoin get-total-supply)
```

Replace `'ST1...` with testnet or devnet principals exposed by Clarinet in the
console environment.
