run:
	podman run -it --rm -u root -v "$$PWD":/curso:z curso-sc:amd64

test_EC5_vulnerable:
	cd ethereum;forge test --match-test test_Atacante_VaciaLaVault_conFloatingPointError -vvvv

test_EC5_fuzz_vulnerable:
	cd ethereum;forge test --match-test testFuzz_Atacante_VaciaLaVault -vvvv

test_EC5_slither_vulnerable:
	cd ethereum;slither src/VaultFloatingVulnerable.sol

test_EC5_fixed:
	cd ethereum;forge test --match-test test_Atacante_FallaRobo -vvvv 

test_EC5_fuzz_fixed:
	cd ethereum;forge test --match-test testFuzz_Atacante_VaciaLaVault -vvvv

test_EC5_slither_fixed:
	cd ethereum;slither src/VaultFloatingVulnerableFixed.sol

