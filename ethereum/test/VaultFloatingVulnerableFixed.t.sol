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
        vm.deal(atacante, 10 ether+1000);
    }

    function test_Atacante_FallaRobo() public {
        //El atacante deposita 1000 wei y recibe 1e6 shares

        // newShares = (1000wei * (0+1000 share offset)) / (0 eth + 1wei) = 1e6 shares
        vm.prank(atacante);
        vault.deposit{value: 1000}();

        //El atacante inyecta dinero sin usar deposit

        vm.prank(atacante);
        (bool ok, ) = address(vault).call{value: 10 ether}("");
        require(ok);

        //Una victima deposita plata y recibe shares
        // newShares = (msg.value * (totalShares + 1)) / (previousBalance +  1000);
        // newShares = (10 eth * (1 share +1 share offset)) / (10 eth +1 + 1000wei) = 20eth/ ~ 10eth = ~2 share
        vm.prank(victima);
        vault.deposit{value: 10 ether}();


        //El atacante retira sus shares
        vm.prank(atacante);
        vault.withdraw(1e6);

        // El atacante nunca debería terminar con más dinero del que invirtió.
        
        assertLe(address(atacante).balance,10 ether+1000, "El atacante robo dinero");
    }

    function test_Fuzz_Atacante_FallaRobo(uint256 donacionAtacante, uint256 depositoVictima) public {

    //Acotamos los posibles valores que genera el fuzzTest
    depositoVictima = bound(depositoVictima, 1 ether, 100 ether);
    donacionAtacante = bound(donacionAtacante, depositoVictima, 500 ether);
    uint256 capitalAtacante = 1000 + donacionAtacante;
    vm.deal(atacante, capitalAtacante);
    vm.deal(victima, depositoVictima);

    // Mantenemos los 1000 wei
    vm.prank(atacante);
    vault.deposit{value: 1000}();

    // El atacante inyecta la donación aleatoria
    vm.prank(atacante);
    (bool ok, ) = address(vault).call{value: donacionAtacante}("");
    require(ok);

    // La víctima deposita su monto aleatorio y recibe shares
    vm.prank(victima);
    vault.deposit{value: depositoVictima}();

    // El atacante retira sus shares
    vm.prank(atacante);
    vault.withdraw(1e6);

    // El atacante nunca debería terminar con más dinero del que invirtió.
    assertLe(address(atacante).balance, capitalAtacante, "Vulnerabilidad detectada: el atacante robo fondos");
}
}