# Intrucciones para correr el TP

## Como correr la VM

Para levantar la maquina virtual se debe correr desde la carpeta del trabajo el comando:

```bash
make run
```

## Comandos correspondientes al codigo de la vulnerabilidad "EC5"

Se pueden encontrar el Smart Contract vulnerable, el arreglado y sus test en:

- `ethereum/src/VaultFloatingVulnerable.sol`
- `ethereum/test/VaultFloatingVulnerable.t.sol`
- `ethereum/src/VaultFloatingVulnerableFixed.sol`
- `ethereum/test/VaultFloatingVulnerableFixed.t.sol`

Se pueden correr los test con los siguientes comandos

```bash
make test_EC5                       Corre todos los tests
make test_EC5_vulnerable            Corre el test normal para el contrato vulnerable
make test_EC5_fuzz_vulnerable       Corre el test fuzz para el contrato vulnerable
make test_EC5_slither_vulnerable    Hace el analisis estatico para el contrato vulnerable
make test_EC5_fixed                 Corre el test normal para el contrato arreglado
make test_EC5_fuzz_fixed            Corre el test fuzz para el contrato arreglado
make test_EC5_slither_fixed         Hace el analisis estatico para el contrato arreglado
```

## Comandos correspondientes al codigo de la vulnerabilidad "C6"

Se pueden encontrar los validadores en los paths:

* `cardano/validators/loan_validator_vulnerable.ak`
* `cardano/validators/loan_validator_partial_fixed.ak`
* `cardano/validators/loan_validator_fixed.ak`

Se pueden correr los test con los siguientes comandos:

```bash
make test_C6                         Corre todos los tests
make test_C6_static                  Hace un chequeo estatico
make test_C6_vulnerable              Corre los test normales para el contrato vulnerable
make test_C6_vulnerable_fuzzer       Corre los test fuzz para el contrato vulnerable
make test_C6_partial_fixed           Corre los test normales para el contrato parcialmente arreglado
make test_C6_partial_fixed_fuzzer    Corre los test fuzz para el contrato parcialmente 
make test_C6_fixed                   Corre los test normales para el contrato arreglado
make test_C6_fixed_fuzzer            Corre los test fuzz para el contrato arreglado
```
