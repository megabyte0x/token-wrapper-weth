//SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import { console2 } from "../lib/forge-std/src/console2.sol";
import { ERC20 } from "@openzeppelin/contracts/token/ERC20/ERC20.sol";

// Good luck!

contract WrappedETH is ERC20("WrappedETH", "WETH") {
    event Deposit(address depositor, uint256 amount);
    event Withdrawal(address withdrawer, uint256 amount);

    receive() external payable {
        deposit();
    }

    fallback() external payable {
        deposit();
    }

    function deposit() public payable {
        require(msg.value > 0, "ZERO_VALUE");
        _mint(msg.sender, msg.value);

        emit Deposit(msg.sender, msg.value);
    }

    function withdraw(uint256 requestedAmount) external {
        uint256 userBalance = balanceOf(msg.sender);
        require(userBalance >= requestedAmount, "EXCESS_TOKEN_REQUESTED");

        _burn(msg.sender, requestedAmount);

        (bool success,) = msg.sender.call{ value: requestedAmount }("");
        require(success, "ETH_TRANSFER_FAILED");

        emit Withdrawal(msg.sender, requestedAmount);
    }
}
