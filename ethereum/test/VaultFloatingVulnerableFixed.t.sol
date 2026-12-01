// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

import "forge-std/Test.sol";
import "../src/VaultFloatingVulnerableFixed.sol";


contract VaultFloatingVulnerableTest is Test {
    VaultFloatingVulnerableFixed vault;
    address victima = makeAddr("victima");
    address atacante = makeAddr("atacante");

    function setUp() public {
        vault = new VaultFloatingVulnerableFixed();
        vm.deal(victima, 10 ether);
        vm.deal(atacante, 30 ether+1000);
    }

    function test_Atacante_FallaRobo() public {
        //El atacante deposita 1000 wei y recibe 1 shares

        // newShares = (1000wei * (0+1 share offset)) / (0 eth + 1000wei) = 1000/1000 = 1 share
        vm.prank(atacante);
        vault.deposit{value: 1000}();

        //El atacante inyecta dinero sin usar deposit

        vm.prank(atacante);
        (bool ok, ) = address(vault).call{value: 4 ether}("");
        require(ok);

        //Una victima deposita plata y recibe shares
        // newShares = (msg.value * (totalShares + 1)) / (previousBalance +  1000);
        // newShares = (10 eth * (1 share +1 share offset)) / (20 eth +1 + 1000wei) = 20eth/ ~ 10eth = ~2 share
        vm.prank(victima);
        vault.deposit{value: 10 ether}();


        //El atacante retira su unica share, la cual absorbio el dinero de la victima
        vm.prank(atacante);
        vault.withdraw(1e6);

        //assertEq(vault.shares(victima),0);
        //assertEq(address(vault).balance,0 ether);
        assertLe(address(atacante).balance,30 ether+1000, "El atacante robo dinero");
    }


}