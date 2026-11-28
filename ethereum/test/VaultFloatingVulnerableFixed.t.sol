// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

import "forge-std/Test.sol";
import "../src/VaultFloatingVulnerableFixed.sol";

contract VaultFloatingInflationTest is Test {
    VaultFloatingVulnerableFixed vault;
    address victima = makeAddr("victima");
    address atacante = makeAddr("atacante");

    function test_atacanteIntentaRobar_yPierdeDinero() public {
        vault = new VaultFloatingVulnerableFixed();
        vm.deal(victima, 10 ether);
        vm.deal(atacante, 10 ether + 1);

        // El atacante deposita 1 wei y recibe 1000 shares:
        // shares = (1 * (0 + 1000)) / (0 + 1) = 1000 shares
        vm.prank(atacante);
        vault.deposit{value: 1}();
        assertEq(address(vault).balance, 1);
        assertEq(vault.shares(atacante), 1000);

        // El atacante inyecta 10 ether sin usar deposit()
        vm.prank(atacante);
        (bool ok, ) = address(vault).call{value: 10 ether-2}("");
        require(ok);
        assertEq(address(vault).balance, 10 ether - 1);

        // La víctima deposita 10 ether y recibe 1000 shares:
        // shares = (10e18 * (1000 + 1000)) / (10e18 ) = 2000 shares
        vm.prank(victima);
        vault.deposit{value: 10 ether}();
        assertEq(address(vault).balance, 20 ether -1);
        assertEq(vault.shares(victima), 2000);

        // El atacante retira sus shares y pierde ~5 ether en lugar de robar
        vm.prank(atacante);
        vault.withdraw(1000);
        assertApproxEqAbs(address(atacante).balance, 5 ether, 0.01 ether);

        // La víctima retira sus shares y gana los ~5 ether que perdió el atacante
        uint256 sharesVictima = vault.shares(victima);
        vm.prank(victima);
        vault.withdraw(sharesVictima);
        assertApproxEqAbs(address(victima).balance, 10 ether, 0.01 ether);

        // En la bóveda quedan ~5 ether bloqueados para siempre
        assertApproxEqAbs(address(vault).balance,5 ether, 10);
    }
}