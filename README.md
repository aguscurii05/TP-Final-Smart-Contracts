# Anexo

## Como correr la VM

Para levantar la maquina virtual se debe correr desde la carpeta del trabajo el comando:

```bash
make run
```

## Comandos correspondientes al codigo de la vulnerabilidad "EC5"

Se pueden encontrar el Smart Contract vulnerable y su test en:

- `ethereum/src/VaultFloatingVulnerable.sol`
- `ethereum/test/VaultFloatingVulnerable.t.sol`

Para correr el test particular, el fuzz test y slither se pueden usar los comandos:

```bash
make test_EC5_vulnerable
make test_EC5_fuzz_vulnerable
make test_EC5_slither_vulnerable
```

Se pueden encontrar el Smart Contract arreglado y su test en:

- `ethereum/src/VaultFloatingVulnerableFixed.sol`
- `ethereum/test/VaultFloatingVulnerableFixed.t.sol`

Para correr el test particular, el fuzz test y slither se pueden usar los comandos:

```bash
make test_EC5_fixed
make test_EC5_fuzz_fixed
make test_EC5_slither_fixed
```