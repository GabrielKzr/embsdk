# ADR 0002 — Seleção e descrição de plataforma no build

- Estado: aceito; descrição de recursos pendente
- Data: 2026-12-30

## Contexto

O build precisa selecionar uma plataforma e sua toolchain antes de configurar os compiladores. A descrição dos recursos deverá orientar a seleção de componentes sem antecipar sua implementação.

## Decisão

- A plataforma é escolhida na linha de comando ou por preset; sua ausência é um erro fatal.
- O `main.cmake` da plataforma declara seu nome, seleciona a toolchain e carrega `platform.cmake`.
- O `platform.cmake` deverá declarar recursos por meio de uma DSL; essas propriedades deverão orientar a seleção de drivers, serviços e testes. A DSL inicial declara cores e seus boots; as demais propriedades e as regras de seleção ainda serão definidas.
- Os presets são hierárquicos, com uma base comum e configurações específicas por plataforma. Atualmente há um preset `esp32-wroom`, sem variantes Debug ou Release.

## Estado atual

A seleção da plataforma e da toolchain e a declaração inicial `core(nome BOOT target)` estão implementadas. A seleção e a linkagem de componentes por recursos ainda não estão implementadas. Cada preset deve usar um diretório de build próprio, com hífens do nome substituídos por sublinhados; o preset atual usa `build_esp32_wroom`.
