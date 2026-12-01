// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.26;

contract VaultFloatingVulnerableFixed {
    uint256 constant VIRTUAL_SHARES = 1000;
    uint256 constant VIRTUAL_ASSETS = 1;
    mapping(address => uint256) public shares;
    uint256 public totalShares = 0;
    
    receive() external payable {}

    function deposit() public payable {
        uint256 previousBalance = address(this).balance - msg.value;

        // 1 wei equivale inicialmente a 1000 shares (mayor granularidad)
        uint256 newShares = (msg.value * (totalShares + VIRTUAL_SHARES)) / (previousBalance + VIRTUAL_ASSETS);

        shares[msg.sender] += newShares;
        totalShares += newShares;
    }

    function withdraw(uint256 sharesToBurn) public {

        uint256 toWithdraw = (sharesToBurn * (address(this).balance + VIRTUAL_ASSETS)) / (totalShares + VIRTUAL_SHARES);

        shares[msg.sender] -= sharesToBurn;
        totalShares -= sharesToBurn;

        (bool ok, ) = payable(msg.sender).call{value: toWithdraw}("");
        require(ok);
    }
}