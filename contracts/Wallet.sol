// SPDX-License-Identifier: MIT
pragma solidity ^0.8.6;


contract MyWill {
    address payable private inheritor;
    address private owner;
    uint256 private amount = 0 ether;
    uint256 private currTime = 0; // 2mins

    constructor (address payable _inheritor) {
        owner = msg.sender;
        inheritor = _inheritor;
        currTime = block.timestamp;
    }

    modifier verifyOwner() {
        require(owner == msg.sender, "You are not the owner of this contract");
        currTime = block.timestamp;
        _;
    }

    modifier verifyInheritor() {
        require(inheritor == msg.sender, "You are not the inheritor of this contract");
        uint timeLeft = getTimeLeft();
        require(timeLeft > 0, "Please wait for few more seconds");
        _;
    }

    function addFund() public payable verifyOwner {
        uint etherAmt = msg.value / 1 ether;
        amount += etherAmt;
    }

    function setInheritor(address payable _inheritor) public verifyOwner {
        inheritor = _inheritor;
    }

    function ping() public verifyOwner returns (string memory) {
        return "Hello owner";
    }

    function getTimeLeft() public view returns (uint) {
        uint timeLeft = 120 - (block.timestamp - currTime);
        if(timeLeft < 0) timeLeft = 0;
        return timeLeft;
    }

    function transfer(address payable to, uint amountToTransfer) public payable verifyOwner  {
        // convert amounts to wei
        uint amountToTransferWei = amountToTransfer * 1 ether;
        uint amountWei = amount * 1 ether;

        require(amountToTransferWei <= amountWei, "You have insufficient funds");

        (bool success, ) = to.call{value: amountToTransferWei}("");

        require(success, "Transfer was successful");
        amount -= amountToTransfer;

    }
    
    function getBalance() public view returns (uint) {
        return amount;
    }

    function drain() public payable verifyInheritor {
        uint amountWei = amount * 1 ether; // changed to wei
        (bool success, ) = inheritor.call{value: amountWei}("");
        require(success, "Transfer was successful");
        amount = 0;
    }
}