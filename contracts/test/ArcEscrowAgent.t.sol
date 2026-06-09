// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/ArcEscrowAgent.sol";
import "../src/MockUSDC.sol";

contract ArcEscrowAgentTest is Test {
    ArcEscrowAgent public escrow;
    MockUSDC public usdc;
    address buyer = address(1);
    address seller = address(2);
    address arbiter = address(3);

    function setUp() public {
        usdc = new MockUSDC();
        escrow = new ArcEscrowAgent(address(usdc));
        usdc.mint(buyer, 1000e6);
        vm.prank(buyer);
        usdc.approve(address(escrow), type(uint256).max);
    }

    function testCreateAndRelease() public {
        vm.prank(buyer);
        uint256 id = escrow.createEscrow(seller, arbiter, 100e6, 1 days);
        assertEq(usdc.balanceOf(address(escrow)), 100e6);
        vm.prank(buyer);
        escrow.release(id);
        assertEq(usdc.balanceOf(seller), 100e6);
    }

    function testRefundBySeller() public {
        vm.prank(buyer);
        uint256 id = escrow.createEscrow(seller, arbiter, 50e6, 1 days);
        vm.prank(seller);
        escrow.refund(id);
        assertEq(usdc.balanceOf(buyer), 1000e6);
    }
}
