# Embedded SDK

Projeto de um SDK de software embarcado bare-metal, desenvolvido incrementalmente desde a infraestrutura de inicialização até os drivers e demais componentes.

O primeiro alvo é o ESP32 original (Xtensa LX6), executado exclusivamente no QEMU da Espressif durante a fase inicial. O projeto pretende evoluir futuramente para múltiplas plataformas, sem antecipar abstrações antes de entender os requisitos concretos.

## Estado atual

O ambiente de desenvolvimento foi preparado e um ELF de teste em C executou com sucesso no QEMU da Espressif. Esse teste utilizou a infraestrutura fornecida pela toolchain e ainda não representa a implementação própria do SDK.

A implementação do startup e do linker script está pendente.

## Documentação

- [Contexto e progresso](docs/CONTEXT.md)
- [Arquitetura](docs/ARCHITECTURE.md)
- [Decisão inicial](docs/decisions/0001-esp32-qemu-first.md)
- [Instruções para agentes](AGENTS.md)

## Ferramentas iniciais

- GCC Xtensa da Espressif 16.2.0
- GDB Xtensa 18.1
- QEMU Espressif 9.2.2

Consultar o contexto técnico para os caminhos de instalação e o procedimento do teste inicial.

## Configuração, build e execução

Com as ferramentas da Espressif no `PATH`, configure e compile usando o preset:

```sh
cmake --fresh --preset esp32-wroom
cmake --build --preset esp32-wroom
```

A opção `--fresh` requer CMake 3.24 ou superior e recria o cache de configuração.

Execute o ELF no QEMU:

```sh
qemu-system-xtensa \
    -machine esp32 \
    -cpu esp32 \
    -nographic \
    -monitor null \
    -kernel build_esp32_wroom/application/hello.elf \
    --semihosting
```
