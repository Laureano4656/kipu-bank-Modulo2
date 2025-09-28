# KipuBank

## Description

KipuBank is a simple smart contract that manages personal ETH vaults. Users can **deposit** ETH into their internal balance and **withdraw** up to a fixed limit per transaction. The contract also enforces a **global deposit cap** (`bankCap`), which is set during deployment.

The code follows security best practices: custom errors, the **checks-effects-interactions** pattern, a simple `nonReentrant` guard, and native transfers using `call` with a `success` check.

---

## Contract address:
0xEAEE4206A0d7260e2033C9F669e320D41bE4A335

---

## Key Features

* User deposits with `deposit()` (external payable function).
* User withdrawals with a per-transaction cap (`maxWithdraw`) set in the constructor.
* Global deposit limit (`bankCap`) set in the constructor.
* Events emitted on deposits and withdrawals (`SuccessfulDeposit`, `SuccessfulWithdrawal`).
* Counters: `totalDeposits` and `totalWithdrawals`.
* Custom errors: `DepositLimitExceeded`, `InsufficientBalance`, `WithdrawLimitExceeded`, `NativeTransferFailed`, `ZeroDeposit`.
* `getBalance(address)` as an external view function.
* `receive()` and `fallback()` revert to enforce usage of `deposit()`.

---

## Prerequisites

* Node.js (optional, if using JS scripts).
* Foundry (recommended): `forge`, `cast`, `anvil` — see instructions at [https://book.getfoundry.sh/](https://book.getfoundry.sh/)
* Alternative: Remix or Hardhat.

---

## Important Files

* `contracts/KipuBank.sol` — main contract.
* `test/` — (recommended) tests using Forge/Foundry.
* `scripts/` — (optional) deployment scripts.

---

## Build and Run Tests (Foundry)

1. Initialize a new Foundry project (if not already):

```bash
forge init kipu-bank
cd kipu-bank
```

2. Copy `contracts/KipuBank.sol` into the `contracts/` folder.

3. Compile:

```bash
forge build
```

4. Run tests (if you add tests):

```bash
forge test
```

---

## Local Deployment with Anvil (Foundry)

1. Start Anvil in a terminal:

```bash
anvil
```

Anvil will output accounts with private keys and an RPC at `http://127.0.0.1:8545`.

2. Deploy using `forge create` (example):

```bash
# from project root
# replace <PRIVATE_KEY> with one from anvil or your local account
forge create --private-key <PRIVATE_KEY> --constructor-args 100000000000000000000 10000000000000000000 src/KipuBank.sol:KipuBank --rpc-url http://127.0.0.1:8545
```

* In this example: `100000000000000000000` = `100 ether` (bankCap) and `10000000000000000000` = `10 ether` (maxWithdraw).

3. `forge create` will return the deployed contract address and tx hash.

---

## Testnet Deployment (e.g., Goerli/Linea) with Foundry

1. Export your private key and RPC URL as environment variables (recommended):

```bash
export PRIVATE_KEY=0x...
export RPC_URL=https://rpc.goerli.example
```

2. Deploy:

```bash
forge create --private-key $PRIVATE_KEY --rpc-url $RPC_URL --constructor-args 100000000000000000000 10000000000000000000 src/KipuBank.sol:KipuBank
```

3. Verify the contract on the block explorer using the tx hash and source code (via Foundry plugins or manually).

---

## How to Interact with the Contract

Examples using `cast` (Foundry):

> **Precondition:** you need the deployed contract address (`<CONTRACT_ADDRESS>`).

### 1) Deposit — send ETH and update `_balances`

```bash
# deposit 1 ETH from a local account
cast send <CONTRACT_ADDRESS> "deposit()" --from <SENDER_ADDRESS> --value 1000000000000000000 --rpc-url http://127.0.0.1:8545
```

* `--value` in wei.
* Reverts if `address(this).balance > bankCap`.

### 2) Withdraw — withdraw ETH

```bash
# withdraw 0.5 ETH
cast send <CONTRACT_ADDRESS> "withdraw(uint256)" 500000000000000000 --from <SENDER_ADDRESS> --rpc-url http://127.0.0.1:8545
```

* Reverts if `_balances[msg.sender] < amount` or `amount > maxWithdraw`.

### 3) Check user balance

```bash
cast call <CONTRACT_ADDRESS> "getBalance(address)" <USER_ADDRESS> --rpc-url http://127.0.0.1:8545
```

### 4) Read public variables

```bash
cast call <CONTRACT_ADDRESS> "bankCap()" --rpc-url http://127.0.0.1:8545
cast call <CONTRACT_ADDRESS> "maxWithdraw()" --rpc-url http://127.0.0.1:8545
cast call <CONTRACT_ADDRESS> "totalDeposits()" --rpc-url http://127.0.0.1:8545
```

### 5) Events

You can filter logs with `cast logs` or via block explorer.

```bash
cast logs --from-block 0 --to-block latest <CONTRACT_ADDRESS> 'SuccessfulDeposit(address,uint256)' --rpc-url http://127.0.0.1:8545
```

---

## Additional Best Practices

* Verify the contract on the block explorer when deployed to a public testnet.
* Add unit tests (Forge) for both positive and negative scenarios.
* Consider using OpenZeppelin `ReentrancyGuard` for a proven implementation.
* If parameters need to be changed after deployment, consider adding an `Ownable`/`onlyOwner` pattern (not required for this project, but useful in production).

---

## Quick Command Summary

```bash
# compile
forge build

# run tests
forge test

# start local node
anvil

# deploy locally (adjust PRIVATE_KEY)
forge create --private-key <PRIVATE_KEY> --constructor-args 100000000000000000000 10000000000000000000 src/KipuBank.sol:KipuBank --rpc-url http://127.0.0.1:8545

# deposit 1 ETH
cast send <CONTRACT_ADDRESS> "deposit()" --from <SENDER_ADDRESS> --value
```
