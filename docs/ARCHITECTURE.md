# Arquitetura do SDK

Estado: etapa de exploração e bootstrap. Este documento não estabelece uma arquitetura definitiva; deverá evoluir com as decisões e os resultados experimentais.

## Escopo atual

- Alvo inicial: ESP32 original, Xtensa LX6.
- Ambiente de execução inicial: QEMU Espressif, máquina `esp32`.
- Linguagens iniciais: C e Assembly.
- Modelo de execução: bare-metal, sem RTOS e sem ESP-IDF como framework.
- Artefato inicial: executável ELF carregado diretamente pelo simulador.

## Fronteiras de responsabilidade

A organização futura deverá distinguir responsabilidades de compilação/linkagem, startup específico da arquitetura, inicialização de plataforma e aplicação. Os nomes de diretórios, interfaces e camadas não estão definidos.

Durante o bootstrap, a prioridade é tornar explícitos:

1. A seleção de arquitetura/toolchain e a configuração de memória.
2. O ponto de entrada e o ambiente de execução requerido pela ABI.
3. A inicialização das regiões de dados, stack e o fluxo para código C.
4. A interface mínima entre a aplicação e o hardware/simulador.
5. As condições de validação com ELF, disassembly, QEMU e GDB.

## Visão do fluxo inicial

```text
C / Assembly
     |
     v
GCC Xtensa + assembler + linker
     |
     v
ELF com segmentos e entry point explícitos
     |
     v
Carregador ELF do QEMU
     |
     v
Startup próprio (a implementar)
     |
     v
main()
     |
     v
Primeiros drivers (etapa posterior)
```

O fluxo acima representa a meta inicial, não um resultado já validado do startup próprio. O primeiro Hello World utilizou o startup da toolchain.

## Decisões pendentes

- ABI e sequência de inicialização mínima.
- Organização dos arquivos de código fonte e linker scripts.
- Estratégia de configuração e build para múltiplos alvos.
- Política de inicialização dos cores, exceções e interrupções.
- Abstrações de arquitetura, plataforma, BSP e HAL.
- Dependência ou não de bibliotecas padrão e rotinas auxiliares.
- Estratégia de boot pela ROM/flash e portabilidade para hardware físico.

Não antecipar essas decisões. Registrar cada escolha duradoura em um ADR.
