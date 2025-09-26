// SPDX-License-Identifier: MIT
pragma solidity 0.8.30;

//El contrato impone un límite global de depósitos (bankCap), definido durante el despliegue.

contract KipuBank {
    /** VARIABLES */
    /// @notice bank capacity in ethers
    uint256 public s_bankCap;
    /// @notice maximum withdrawal limit per transaction in ethers
    uint256 public immutable s_maxWithdraw;
    /// @notice total number of deposits
    uint256 public s_totalDeposits;
    /// @notice total number of withdrawals
    uint256 public s_totalWithdrawals;

    /// @notice mapping to track user balances
    mapping(address => uint256) private s_balances;

    /// @notice reentrancy guard variable
    uint8 private _locked;

    //** EVENTS */
    /// @notice events for deposit and withdrawal actions
    event succesfulDeposit(address indexed user, uint256 amount);
    event succesfulWithdraw(address indexed user, uint256 amount);

    //** ERRORS */
    /// @notice Insufficient balance for withdrawal
    error InsufficientBalance(uint256 available, uint256 required);
    /// @notice Deposit would exceed bank capacity
    error DepositLimitExceeded(uint256 limit, uint256 attempted);
    /// @notice Withdrawal would exceed maximum limit
    error WithdrawLimitExceeded(uint256 limit, uint256 attempted);
    /// @notice Native currency transfer failed
    error NativeTransferFailed(address to, uint256 amount);
    /// @notice Deposit amount is negative or zero
    error NegativeDeposit();

    /** MODIFIERS */
    modifier noReentrant() {
        if (_locked == 1) {
            revert();
        }
        _locked = 1;
        _;
        _locked = 0;
    }

    /** FUNCTIONS */

    /**
     * @notice Allows users to deposit native cryptocurrency into the bank.
     * @dev Reverts if the deposit would exceed the bank's total capacity or if the amount is negative.
     */
    function deposit() external payable noReentrant {
        if (msg.value <= 0) revert NegativeDeposit();
        if (address(this).balance > s_bankCap)
            revert DepositLimitExceeded(s_bankCap, address(this).balance);

        s_balances[msg.sender] += msg.value;
        unchecked {
            s_totalDeposits++;
        }
        emit succesfulDeposit(msg.sender, msg.value);
    }
    /**
     * @notice Allows users to withdraw native cryptocurrency from the bank.
     * @dev Reverts if the withdrawal exceeds the user's balance or the maximum withdrawal limit.
     * @param amount The amount of native cryptocurrency to withdraw.
     */
    function withdraw(uint256 amount) external noReentrant {
        if (amount > s_balances[msg.sender])
            revert InsufficientBalance(s_balances[msg.sender], amount);

        if (amount > s_maxWithdraw)
            revert WithdrawLimitExceeded(s_maxWithdraw, amount);

        s_balances[msg.sender] -= amount;
        _sendNative(payable(msg.sender), amount);
        unchecked {
            s_totalWithdrawals++;
        }

        emit succesfulWithdraw(msg.sender, amount);
    }
    /**
     *@notice Return the balance of a specific address
     *@param user The address to query the balance of
     *@return The balance of the specified address
     */
    function getAdressBalance(address user) external view returns (uint256) {
        return s_balances[user];
    }

    /**
     *@notice Return the total balance held by the bank contract
     *@return The total balance of the bank contract
     */
    function getBankBalance() external view returns (uint256) {
        return address(this).balance;
    }

    /**
     * @notice Internal function to send native cryptocurrency
     * @dev Reverts if the transfer fails
     * @param to The recipient address
     * @param amount The amount to send
     */
    function _sendNative(address payable to, uint256 amount) private {
        (bool success, ) = to.call{value: amount}("");
        if (!success) revert NativeTransferFailed(to, amount);
    }

    /**
     * @notice Constructor to initialize the bank with a capacity and maximum withdrawal limit
     * @param _bankCap The maximum total deposits the bank can hold
     * @param _maxWithdraw The maximum amount that can be withdrawn in a single transaction
     */
    constructor(uint256 _bankCap, uint256 _maxWithdraw) {
        s_bankCap = _bankCap;
        s_maxWithdraw = _maxWithdraw;
    }

    receive() external payable {
        this.deposit();
    }
    fallback() external payable {
        revert NegativeDeposit();
    }
}
