// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.26;


contract VaultFloatingVulnerable {
    uint256 constant ETH_PER_SHARE = 1000; //Esto es lo mismo que hacer 1e3 wei
    mapping(address => uint256) public shares;
    uint256 public totalShares = 0;

    receive() external payable {}

    function deposit() public payable{
        require(msg.value > 0);
        uint256 previousBalance = address(this).balance - msg.value;
        uint256 newShares;

        if (totalShares == 0) {
            newShares = msg.value / ETH_PER_SHARE;
        } else {
            newShares = (msg.value * totalShares) / previousBalance;
        }

        shares[msg.sender] += newShares;
        totalShares += newShares;
    }

    function withdraw(uint256 sharesToBurn) public {
        require(sharesToBurn <= shares[msg.sender]);

        uint256 toWithdraw = (sharesToBurn * address(this).balance) / totalShares;

        shares[msg.sender] -= sharesToBurn;
        totalShares -= sharesToBurn;

        (bool ok, ) = payable(msg.sender).call{value: toWithdraw}("");
        require(ok);
    }


}