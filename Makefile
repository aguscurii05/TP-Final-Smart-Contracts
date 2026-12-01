run:
	podman run -it --rm -u root -v "$$PWD":/curso:z curso-sc:amd64

test_EC5_vulnerable:
	cd ethereum;forge test --match-test test_Atacante_RobaLaVault_conFloatingPointError -vvvv

test_EC5_fuzz_vulnerable:
	cd ethereum;forge test --match-test test_Fuzz_Atacante_RobaLaVault_conFloatingPointError -vvvv

test_EC5_slither_vulnerable:
	cd ethereum;slither src/VaultFloatingVulnerable.sol

test_EC5_fixed:
	cd ethereum;forge test --match-test test_Atacante_FallaRobo -vvvv 

test_EC5_fuzz_fixed:
	cd ethereum;forge test --match-test test_Fuzz_Atacante_FallaRobo -vvvv

test_EC5_slither_fixed:
	cd ethereum;slither src/VaultFloatingVulnerableFixed.sol

test_C6:
	cd cardano;aiken check

test_C6_vulnerable:
	cd cardano && aiken check -m "loan_validator_vulnerable.{..}"

test_C6_partial_fixed:
	cd cardano && aiken check -m "loan_validator_partial_fixed.{..}"

test_C6_fixed:
	cd cardano && aiken check -m "loan_validator_fixed.{..}"

