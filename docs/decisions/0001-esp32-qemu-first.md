# ADR 0001 — Começar pelo ESP32 no QEMU

- Estado: aceito para a fase inicial
- Data: 2026-12-29

## Contexto

O objetivo é construir um SDK bare-metal próprio, começando com uma configuração de execução simples e reproduzível. Desenvolver simultaneamente para múltiplas arquiteturas, lidar com boot físico ou incluir um RTOS aumentaria o escopo antes de compreender a infraestrutura mínima.

Foi validado que a toolchain da Espressif e o QEMU permitem compilar e executar um ELF diretamente, sem utilizar o ESP-IDF como framework. Um Hello World executou com sucesso usando os specs da toolchain e semihosting.

## Decisão

- Utilizar inicialmente o ESP32 original (Xtensa LX6).
- Trabalhar exclusivamente com a máquina `esp32` do fork oficial do QEMU da Espressif durante a fase de bootstrap.
- Usar C e Assembly, com GCC/GDB da Espressif.
- Não depender do ESP-IDF ou de FreeRTOS no código do SDK.
- Analisar o runtime fornecido pela toolchain como referência de comportamento e substituí-lo incrementalmente por startup e linker script próprios.
- Adiar a imagem de flash, o boot físico e o suporte a outras plataformas até a base mínima estar estabelecida.

## Consequências

- É possível testar e depurar ELF rapidamente, sem dispositivo físico.
- O fluxo de carregamento inicial não necessariamente corresponde ao boot do hardware real.
- O QEMU não deve ser tratado como um modelo fiel de todos os periféricos, dos timings ou das condições de reset do ESP32.
- A portabilidade e a compatibilidade com hardware deverão ser verificadas em fases posteriores.
- A arquitetura multiplataforma permanece um objetivo futuro, não uma abstração a implementar imediatamente.
