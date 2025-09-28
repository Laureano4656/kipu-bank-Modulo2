# KipuBank

## Descripción

KipuBank es un contrato inteligente simple para administrar bóvedas personales de ETH. Los usuarios pueden **depositar** ETH en su saldo interno y **retirar** hasta un límite por transacción. El contrato aplica además un **límite global de fondos** (`bankCap`) que se fija en el despliegue.

El código sigue buenas prácticas de seguridad: errores personalizados, patrón **checks-effects-interactions**, un `nonReentrant` guard simple y transferencias nativas con `call` verificando el `success`.

---

## Contrato deployeado en sepolia:
* 

## Características principales

* Depósitos por usuario usando `deposit()` (función `external payable`).
* Retiros por usuario con un tope por transacción (`maxWithdraw`) fijado en el constructor.
* Límite global de fondos (`bankCap`) fijado en el constructor.
* Eventos en depósitos y retiros (`SuccessfulDeposit`, `SuccessfulWithdrawal`).
* Contadores: `totalDeposits` y `totalWithdrawals`.
* Errores personalizados: `DepositLimitExceeded`, `InsufficientBalance`, `WithdrawLimitExceeded`, `NativeTransferFailed`, `ZeroDeposit`.
* Función `getBalance(address)` como `external view`.
* `receive()` y `fallback()` revertiendo para forzar uso de `deposit()`.

---

## Prerrequisitos

* Node.js (opcional, si usas scripts JS).
* Foundry (recomendado): `forge`, `cast`, `anvil` — instrucciones: [https://book.getfoundry.sh/](https://book.getfoundry.sh/)
* Alternativa: Remix o Hardhat.

---

## Archivos importantes

* `contracts/KipuBank.sol` — contrato principal.
* `test/` — (recomendado) tests usando Forge/Foundry.
* `scripts/` — (opcional) scripts de despliegue.

---

## Compilar y ejecutar tests (Foundry)

1. Inicializar proyecto Foundry (si no lo hiciste):

```bash
forge init kipu-bank
cd kipu-bank
```

2. Copiar `contracts/KipuBank.sol` en la carpeta `contracts/`.

3. Compilar:

```bash
forge build
```

4. Ejecutar tests (si añadiste tests):

```bash
forge test
```

---

## Despliegue local con Anvil (Foundry)

1. Levantar Anvil en una terminal:

```bash
anvil
```

Anvil mostrará cuentas con claves privadas y una RPC en `http://127.0.0.1:8545`.

2. Desplegar usando `forge create` (ejemplo):

```bash
# desde la raíz del proyecto
# reemplaza <PRIVATE_KEY> por una de las claves de anvil o tu cuenta local
forge create --private-key <PRIVATE_KEY> --constructor-args 100000000000000000000 10000000000000000000 src/KipuBank.sol:KipuBank --rpc-url http://127.0.0.1:8545
```

* En el ejemplo arriba: `100000000000000000000` = `100 ether` (bankCap) y `10000000000000000000` = `10 ether` (maxWithdraw).

3. `forge create` te devolverá la dirección desplegada y la transacción.

---

## Despliegue a testnet (ej. Goerli/Linea) con Foundry

1. Añadir clave privada y RPC en variables de entorno o en `foundry.toml` (recomendado: variables de entorno).

```bash
export PRIVATE_KEY=0x...
export RPC_URL=https://rpc.goerli.example
```

2. Desplegar:

```bash
forge create --private-key $PRIVATE_KEY --rpc-url $RPC_URL --constructor-args 100000000000000000000 10000000000000000000 src/KipuBank.sol:KipuBank
```

3. Verifica el contrato en el explorador usando la tx y el código fuente (Foundry/etherscan plugins o manualmente en el explorer).

---

## Cómo interactuar con el contrato

A continuación ejemplos usando `cast` (Foundry) y comandos generales:

> **Precondición:** conoce la dirección del contrato desplegado (`<CONTRACT_ADDRESS>`).

### 1) Deposit — enviar ETH y que se registre en `_balances`

```bash
# depositar 1 ETH desde la cuenta 0 de anvil (ejemplo)
cast send <CONTRACT_ADDRESS> "deposit()" --from <SENDER_ADDRESS> --value 1000000000000000000 --rpc-url http://127.0.0.1:8545
```

* `--value` en wei.
* La función revertirá si el depósito hace que `address(this).balance > bankCap`.

### 2) Withdraw — retirar ETH

```bash
# retirar 0.5 ETH
cast send <CONTRACT_ADDRESS> "withdraw(uint256)" 500000000000000000 --from <SENDER_ADDRESS> --rpc-url http://127.0.0.1:8545
```

* Revertirá si `_balances[msg.sender] < amount` o `amount > maxWithdraw`.

### 3) Consultar balance interno

```bash
cast call <CONTRACT_ADDRESS> "getBalance(address)" <USER_ADDRESS> --rpc-url http://127.0.0.1:8545
```

### 4) Leer variables públicas

```bash
cast call <CONTRACT_ADDRESS> "bankCap()" --rpc-url http://127.0.0.1:8545
cast call <CONTRACT_ADDRESS> "maxWithdraw()" --rpc-url http://127.0.0.1:8545
cast call <CONTRACT_ADDRESS> "totalDeposits()" --rpc-url http://127.0.0.1:8545
```

### 5) Eventos

* Puedes filtrar logs con `cast logs` o usar herramientas como Etherscan/Alchemy.

```bash
cast logs --from-block 0 --to-block latest <CONTRACT_ADDRESS> 'SuccessfulDeposit(address,uint256)' --rpc-url http://127.0.0.1:8545
```

---

## Buenas prácticas adicionales

* Verifica el contrato en el block explorer si lo despliegas en una testnet pública.
* Añade tests unitarios (Forge) para garantizar la lógica y las condiciones de revert.
* Considera integrar OpenZeppelin `ReentrancyGuard` si prefieres la implementación probada y auditada.
* Si necesitas cambiar parámetros después del deploy, añade un patrón de `Ownable`/`onlyOwner` con cuidado (no solicitado por el TP, pero útil en producción).

---

## Ejemplo de comandos rápidos (resumen)

```bash
# compilar
forge build

# tests
forge test

# arrancar nodo local
anvil

# desplegar a local (ajusta PRIVATE_KEY)
forge create --private-key <PRIVATE_KEY> --constructor-args 100000000000000000000 10000000000000000000 src/KipuBank.sol:KipuBank --rpc-url http://127.0.0.1:8545

# depositar 1 ETH
cast send <CONTRACT_ADDRESS> "deposit()" --from <SENDER_ADDRESS> --value 1000000000000000000 --rpc-url http://127.0.0.1:8545

# retirar 0.1 ETH
cast send <CONTRACT_ADDRESS> "withdraw(uint256)" 100000000000000000 --from <SENDER_ADDRESS> --rpc-url http://127.0.0.1:8545

# consultar balance
cast call <CONTRACT_ADDRESS> "getBalance(address)" <SENDER_ADDRESS> --rpc-url http://127.0.0.1:8545
```
