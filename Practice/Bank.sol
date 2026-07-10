// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract SimpleBank {
    // --- State Variables ---
    // Track each user's balance
    mapping(address => uint256) private _balances;

    // --- Custom Errors ---
    error DepositAmountMustBeGreaterThanZero();
    error InsufficientBalance(uint256 requested, uint256 available);
    error WithdrawalFailed();

    // --- Events ---
    event Deposited(address indexed user, uint256 amount);
    event Withdrawn(address indexed user, uint256 amount);

    // --- Functions ---

    /**
     * @notice Allows users to deposit ETH into the contract.
     */
    function deposit() external payable {
        if (msg.value == 0) {
            revert DepositAmountMustBeGreaterThanZero();
        }

        // Update state
        _balances[msg.sender] += msg.value;

        // Emit event
        emit Deposited(msg.sender, msg.value);
    }

    /**
     * @notice Allows users to withdraw their own ETH.
     * @param amount The amount of ETH (in wei) to withdraw.
     */
    function withdraw(uint256 amount) external {
        uint256 userBalance = _balances[msg.sender];
        
        if (amount > userBalance) {
            revert InsufficientBalance({
                requested: amount,
                available: userBalance
            });
        }

        // Effects: Update the state BEFORE making the external call (Prevents Reentrancy)
        _balances[msg.sender] -= amount;

        // Interactions: Transfer the ETH
        (bool success, ) = msg.sender.call{value: amount}("");
        if (!success) {
            revert WithdrawalFailed();
        }

        // Emit event
        emit Withdrawn(msg.sender, amount);
    }

    /**
     * @notice Returns the balance of a specific user.
     * @param user The address of the user to check.
     */
    function getBalance(address user) external view returns (uint256) {
        return _balances[user];
    }
}