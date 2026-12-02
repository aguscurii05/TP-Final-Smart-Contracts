run:
	podman run -it --rm -u root -v "$$PWD":/curso:z curso-sc:amd64

test_EC5:
	cd ethereum;forge test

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

#Cardano---------------------------------------------------------------------
test_C6:
	cd cardano;aiken check

test_C6_static:
	cd cardano;aiken build
test_C6_vulnerable:
	cd cardano && aiken check -m "loan_validator_vulnerable.{loan_with_only_one_input,double_satisfaction_with_two_loans,double_satisfaction_with_loan_and_nft_vulnerable}"

test_C6_vulnerable_fuzzer:
	cd cardano && aiken check --max-success 1000 -m "loan_validator_vulnerable.{fuzzer_with_two_loans,fuzzer_loan_and_nft}"

test_C6_partial_fixed:
	cd cardano && aiken check -m "loan_validator_partial_fixed.{loan_with_only_one_input,double_satisfaction_fails_with_two_loans,double_satisfaction_with_loan_and_nft_vulnerable}"

test_C6_partial_fixed_fuzzer:
	cd cardano && aiken check --max-success 1000 -m "loan_validator_partial_fixed.{fuzzer_with_two_loans,fuzzer_loan_and_nft}"

test_C6_fixed:
	cd cardano && aiken check -m "loan_validator_fixed.{loan_with_only_one_input,double_satisfaction_fails_with_two_loans,double_satisfaction_fails_with_loan_and_nft_vulnerable}"

test_C6_fixed_fuzzer:
	cd cardano && aiken check --max-success 1000 -m "loan_validator_fixed.{fuzzer_with_two_loans,fuzzer_loan_and_nft}"

