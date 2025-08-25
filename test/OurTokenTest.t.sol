// SPDX-License-Identifier: MIT
pragma solidity ^0.8.22;

import {Test} from "forge-std/Test.sol";
import {DeployScript} from "../script/DeployScript.s.sol";
import {OurToken} from "../src/OurToken.sol";
import {IERC20Errors} from "@openzeppelin/contracts/interfaces/draft-IERC6093.sol";

contract OurTokenTest is Test, IERC20Errors {
    uint256 private constant STARTING_BALANCE = 100 ether;

    OurToken private token;
    DeployScript private deployer;

    address private alice = makeAddr("alice");
    address private bob = makeAddr("bob");

    function setUp() public {
        deployer = new DeployScript();
        token = deployer.run();
        vm.prank(msg.sender);
        token.transfer(bob, STARTING_BALANCE);
    }

    function test_bobBalance() public view {
        assertEq(STARTING_BALANCE, token.balanceOf(bob));
    }

    function test_allowances() public {
        uint256 initialAllowance = 1000;
        uint256 transferAmount = 500;

        vm.prank(bob);
        token.approve(alice, initialAllowance);
        assertEq(initialAllowance, token.allowance(bob, alice));

        vm.prank(alice);
        token.transferFrom(bob, alice, transferAmount);
        assertEq(token.balanceOf(alice), transferAmount);
        assertEq(token.balanceOf(bob), STARTING_BALANCE - transferAmount);
    }

    function test_transfer() public {
        uint256 transferAmount = 10 ether;

        vm.prank(bob);
        token.transfer(alice, transferAmount);

        assertEq(token.balanceOf(alice), transferAmount);
        assertEq(token.balanceOf(bob), STARTING_BALANCE - transferAmount);
    }

    function test_transferRevertInsufficientBalance() public {
        uint256 transferAmount = STARTING_BALANCE + 1;

        bytes memory expectedRevert =
            abi.encodeWithSelector(ERC20InsufficientBalance.selector, bob, token.balanceOf(bob), transferAmount);
        vm.expectRevert(expectedRevert);

        vm.prank(bob);
        token.transfer(alice, transferAmount);
    }

    function test_allowanceRevertInsufficientAllowance() public {
        uint256 initialAllowance = 500;
        uint256 transferAmount = 600;

        vm.prank(bob);
        token.approve(alice, initialAllowance);

        bytes memory expectedRevert = abi.encodeWithSelector(
            ERC20InsufficientAllowance.selector, alice, token.allowance(bob, alice), transferAmount
        );
        vm.expectRevert(expectedRevert);

        vm.prank(alice);
        token.transferFrom(bob, alice, transferAmount);
    }

    function test_allowanceDecrease() public {
        uint256 initialAllowance = 1000;
        uint256 transferAmount = 400;

        vm.prank(bob);
        token.approve(alice, initialAllowance);

        vm.prank(alice);
        token.transferFrom(bob, alice, transferAmount);

        assertEq(token.allowance(bob, alice), initialAllowance - transferAmount);
    }

    function test_totalSupply() public view {
        uint256 initialSupply = token.totalSupply();

        assertEq(initialSupply, STARTING_BALANCE + token.balanceOf(msg.sender));
    }

    function test_mint() public {
        uint256 mintAmount = 50 ether;

        vm.prank(msg.sender);
        token.mint(alice, mintAmount);

        assertEq(token.balanceOf(alice), mintAmount);
        assertEq(token.totalSupply(), STARTING_BALANCE + token.balanceOf(msg.sender) + mintAmount);
    }

    function test_transferRevertZeroAddress() public {
        vm.prank(bob);
        vm.expectRevert();
        token.transfer(address(0), 10 ether);
    }

    function test_approveZeroAddressRevert() public {
        vm.prank(bob);
        vm.expectRevert();
        token.approve(address(0), 100);
    }

    function test_transferToSelf() public {
        uint256 transferAmount = 10 ether;

        vm.prank(bob);
        token.transfer(bob, transferAmount);

        assertEq(token.balanceOf(bob), STARTING_BALANCE);
    }
}
