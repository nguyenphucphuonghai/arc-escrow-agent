// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

interface IERC20 {
    function transferFrom(address from, address to, uint256 amount) external returns (bool);
    function transfer(address to, uint256 amount) external returns (bool);
    function balanceOf(address account) external view returns (uint256);
}

/// @title ArcEscrowAgent - USDC escrow for two-party agreements on Arc
contract ArcEscrowAgent {
    IERC20 public immutable usdc;
    enum Status { None, Active, Released, Refunded, Disputed }
    struct Escrow {
        address buyer;
        address seller;
        address arbiter;
        uint256 amount;
        Status status;
        uint256 deadline;
    }
    uint256 public nextId;
    mapping(uint256 => Escrow) public escrows;

    event EscrowCreated(uint256 indexed id, address buyer, address seller, uint256 amount);
    event EscrowReleased(uint256 indexed id);
    event EscrowRefunded(uint256 indexed id);
    event EscrowDisputed(uint256 indexed id);

    constructor(address _usdc) { usdc = IERC20(_usdc); }

    function createEscrow(address seller, address arbiter, uint256 amount, uint256 duration) external returns (uint256 id) {
        require(amount > 0, "zero amount");
        require(seller != address(0) && arbiter != address(0), "zero addr");
        require(usdc.transferFrom(msg.sender, address(this), amount), "transfer failed");
        id = nextId++;
        escrows[id] = Escrow(msg.sender, seller, arbiter, amount, Status.Active, block.timestamp + duration);
        emit EscrowCreated(id, msg.sender, seller, amount);
    }

    function release(uint256 id) external {
        Escrow storage e = escrows[id];
        require(e.status == Status.Active, "not active");
        require(msg.sender == e.buyer || msg.sender == e.arbiter, "not authorized");
        e.status = Status.Released;
        require(usdc.transfer(e.seller, e.amount), "transfer failed");
        emit EscrowReleased(id);
    }

    function refund(uint256 id) external {
        Escrow storage e = escrows[id];
        require(e.status == Status.Active, "not active");
        require(msg.sender == e.seller || msg.sender == e.arbiter || block.timestamp > e.deadline, "not authorized");
        e.status = Status.Refunded;
        require(usdc.transfer(e.buyer, e.amount), "transfer failed");
        emit EscrowRefunded(id);
    }

    function dispute(uint256 id) external {
        Escrow storage e = escrows[id];
        require(e.status == Status.Active, "not active");
        require(msg.sender == e.buyer || msg.sender == e.seller, "not party");
        e.status = Status.Disputed;
        emit EscrowDisputed(id);
    }
}
