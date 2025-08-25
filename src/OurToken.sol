// SPDX-License-Identifier: MIT
pragma solidity ^0.8.22;

import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";

/**
 * @title A sample ERC20 contract
 * @author Gabriele Del Monte
 * @notice This contract is for creating a ERC20 token
 * @dev Implements OpenZeppelin ERC20
 */
contract OurToken is ERC20 {
    constructor(uint256 initialSupply) ERC20("Our Token", "ORTKN") {
        _mint(msg.sender, initialSupply);
    }

    function mint(address to, uint256 amount) public {
        _mint(to, amount);
    }
}
