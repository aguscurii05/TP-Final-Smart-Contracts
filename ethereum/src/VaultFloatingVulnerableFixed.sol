// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.26;


contract VaultFloatingVulnerableFixed {
    //uint256 constant ethPerShare = 0.5 ether; //Esto es lo mismo que hacer 5e17 wei
    mapping(address => uint256) public shares;
    uint256 public totalShares;

    receive() external payable {}

    function deposit() public payable{
        require(msg.value > 0);
        uint256 previousBalance = address(this).balance - msg.value;
        uint256 newShares;

        newShares = (msg.value * (totalShares + 1000)) / (previousBalance +  1);

        shares[msg.sender] += newShares;
        totalShares += newShares;
    }

    function withdraw(uint256 sharesToBurn) public {
        require(sharesToBurn <= shares[msg.sender]);

        uint256 toWithdraw = (sharesToBurn * (address(this).balance +1)) / (totalShares+1000);

        shares[msg.sender] -= sharesToBurn;
        totalShares -= sharesToBurn;

        (bool ok, ) = payable(msg.sender).call{value: toWithdraw}("");
        require(ok);
    }


}