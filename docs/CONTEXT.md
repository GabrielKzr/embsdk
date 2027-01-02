# Contexto de desenvolvimento

Última atualização: 2 de janeiro de 2027.

Este documento consolida as decisões, resultados e pendências da conversa de origem no ChatGPT, para continuar o projeto em um agente local no VS Code/Codex. Não é uma especificação final, nem uma transcrição integral. Atualizá-lo quando houver progresso relevante.

## 1. Objetivo e método

Desenvolver um SDK próprio para sistemas embarcados, começando pelo ESP32 original (ESP32-WROOM-32, Xtensa LX6). A intenção é construir uma base reutilizável para outras arquiteturas no futuro, mas não projetar uma abstração multiplataforma prematuramente.

Escopo inicial acordado:

- Trabalhar somente com um simulador por um período: QEMU, fork oficial da Espressif, máquina `esp32`.
- Trabalhar bare-metal, sem FreeRTOS, ESP-IDF como framework, ou HAL/BSP prontos.
- Começar com a menor aplicação executável possível.
- Entender e assumir gradualmente o controle do linker, startup, ABI, seções de memória e execução.
- Implementar UART posteriormente, diretamente pelos registradores.
- Deixar exceções, interrupções, multiprocessamento e demais periféricos para etapas posteriores, salvo quando indispensáveis ao startup mínimo.
- Não definir estrutura de código, APIs de HAL/BSP ou sistema de build definitivo antes de discutir a necessidade.
- Não é necessário resolver inicialmente a geração de imagens de flash ou o boot físico. A execução direta de um ELF no QEMU está funcionando.

Gabriel prefere explicações técnicas concretas, avançar etapa por etapa, questionar os mecanismos internos e evitar indireções desnecessárias. O projeto deve ser construído em colaboração, não como uma implementação completa entregue de uma vez. Código, identificadores e comentários técnicos podem usar inglês; a conversa pode permanecer em português.

## 2. Experiência relevante do desenvolvedor

Gabriel trabalha com engenharia de computação e tem experiência em software embarcado e redes. Já estudou/utilizou:

- ARM Cortex-M55, FVP, boot/reset handlers, VTOR, MSP/PSP, ABI, exceções e linker scripts GNU.
- Xtensa (incluindo experiências anteriores com outros cores), registradores, temporizadores e execução simulada.
- RISC-V 32/64 bits, QEMU virt, FreeRTOS e drivers de GPIO, UART e SPI.
- C, Assembly, CMake, código de baixo nível, sections do linker e mecanismos de registro por seções.
- Projetos de logging, tratamento de erros e HALs no trabalho, sem que isso implique reutilização de código proprietário ou decisões já tomadas para este SDK.

## 3. Ambiente local validado

O computador foi atualizado do Ubuntu 24.04.5 LTS para Ubuntu 26.04.1 LTS (codinome `resolute`). Validações após a migração:

- Kernel: `7.0.0-56-generic`.
- APT íntegro (`sudo apt-get check`).
- NVIDIA RTX 3050, driver 580.196.11, operacional.
- 53 GB livres no último levantamento de espaço.
- VS Code 1.151.1.
- Shell: Zsh.
- Xpra e GNS3 reinstalados/atualizados; repositórios Brave, VS Code, GNS3 e Xpra estável reativados.

Toolchains RISC-V preservadas para futuras plataformas:

| Ferramenta | Versão | Caminho |
|---|---|---|
| GCC RISC-V 32 bits | 15.2.0 | `/opt/riscv/bin/riscv32-unknown-elf-gcc` |
| GCC RISC-V 64 bits | 15.2.0 | `/opt/riscv64/bin/riscv64-unknown-elf-gcc` |
| GDB RISC-V 32 bits | 17.1 | `/opt/riscv/bin/riscv32-unknown-elf-gdb` |
| GDB RISC-V 64 bits | 17.1 | `/opt/riscv64/bin/riscv64-unknown-elf-gdb` |

Os GDBs RISC-V dependem de `libpython3.12.so.1.0`. O pacote `libpython3.12t64` foi marcado como manual para que o APT não o removesse. Versões das toolchains e funcionamento dos GDBs foram confirmados após a limpeza.

### 3.1. ESP32

Binários oficiais pré-compilados, extraídos em `/opt/esp32`. Não foi necessário instalar o ESP-IDF.

| Ferramenta | Versão | Executável |
|---|---|---|
| GCC | 16.2.0 (esp-16.2.0_20261109) | `xtensa-esp32-elf-gcc` |
| GDB | 18.1 (esp-gdb, 20261216) | `xtensa-esp32-elf-gdb` |
| QEMU | 9.2.2 (esp_develop_9.2.2_20260417) | `qemu-system-xtensa` |

Diretórios:

- `/opt/esp32/xtensa-esp-elf/bin`
- `/opt/esp32/xtensa-esp-elf-gdb/bin`
- `/opt/esp32/qemu/bin`

Configuração utilizada no `~/.zshrc`:

```sh
export ESP32_TOOLS=/opt/esp32

export PATH="$ESP32_TOOLS/xtensa-esp-elf/bin:$PATH"
export PATH="$ESP32_TOOLS/xtensa-esp-elf-gdb/bin:$PATH"
export PATH="$ESP32_TOOLS/qemu/bin:$PATH"
```

O diretório do QEMU da Espressif precede o QEMU do Ubuntu no PATH; isso é intencional, mas pode afetar executáveis homônimos.

`which qemu-system-xtensa` confirmou `/opt/esp32/qemu/bin/qemu-system-xtensa`. A listagem de máquinas confirmou `esp32` e `esp32s3`. O primeiro alvo continua sendo `esp32`, não o S3.

O GDB genérico sem sufixo de Python (`xtensa-esp-elf-gdb`) não está presente. O executável `xtensa-esp32-elf-gdb` funcionou. O pacote inclui variantes vinculadas a diferentes versões de Python e uma variante sem Python.

O wrapper GCC específico do ESP32 seleciona a configuração `-mdynconfig=xtensa_esp32.so` e a multilib `esp32`.

## 4. Teste de infraestrutura concluído

No diretório separado `../hello`, foi compilado um arquivo `main.c` contendo uma função `main` que chama `printf("Hello, ESP32!\n")` e retorna 0. O ELF existente está em `../hello/main.elf`.

Compilação:

```sh
xtensa-esp32-elf-gcc \
    -g -O0 \
    -specs=sim.elf.specs \
    -specs=sys.qemu.specs \
    main.c -o main.elf
```

Execução:

```sh
qemu-system-xtensa \
    -machine esp32 \
    -cpu esp32 \
    -nographic \
    -monitor null \
    -kernel main.elf \
    --semihosting
```

Saída observada:

```text
Not initializing SPI Flash
Warning: both -bios and -kernel arguments specified. Only loading the the -kernel file.
Hello, ESP32!
```

O processo retornou ao terminal. Logo, o carregamento de ELF diretamente no QEMU e o semihosting foram validados.

Importante: este teste usa o runtime fornecido pela toolchain (startup, linker scripts, libc, libgloss e semihosting). Ele não é o firmware próprio do SDK e não comprova o funcionamento do boot físico ou de um driver UART.

## 5. Análise da toolchain

Os dois arquivos specs foram encontrados pela toolchain. Para consultar:

```sh
cat "$(xtensa-esp32-elf-gcc -print-file-name=sim.elf.specs)"
cat "$(xtensa-esp32-elf-gcc -print-file-name=sys.qemu.specs)"
```

O primeiro seleciona o startup `crt1-sim.o` e adiciona `libc`, `libgloss`, `libpthread_stubs` e os scripts `memory.elf.ld` e `app.elf.ld`.

O segundo modifica a sequência de linkagem para incluir `libsys_qemu`, responsável pelas operações via semihosting.

Usamos a opção `-###` do GCC para verificar os comandos sem executá-los. Confirmamos que o GCC chama o assembler com a configuração `xtensa_esp32.so` e o `collect2` com:

- `crt1-sim.o` antes do objeto da aplicação;
- `-lgcc`, `-lc`, `-lgloss`, `-lpthread_stubs`;
- `--script .../esp32/memory.elf.ld`;
- `--script .../esp32/app.elf.ld`;
- `-lsys_qemu`, em um grupo de bibliotecas;
- `crtend.o` e `crtn.o`.

Não foi necessário passar explicitamente `-T` no teste porque os specs forneciam os scripts.

### 5.1. Linker scripts fornecidos

Os arquivos foram examinados com:

```sh
cat "$(xtensa-esp32-elf-gcc -print-file-name=memory.elf.ld)"
cat "$(xtensa-esp32-elf-gcc -print-file-name=app.elf.ld)"
```

Mapa configurado por padrão:

| Região do script | Início | Tamanho | Último endereço |
|---|---|---|---|
| `iram_seg` | 0x40078000 | 0x28000 (160 KiB) | 0x4009FFFF |
| `dram_seg` | 0x3FFF0000 | 0x10000 (64 KiB) | 0x3FFFFFFF |

O símbolo opcional `entire_dram_seg` definido durante a linkagem seleciona DRAM a partir de 0x3FFB0000 com tamanho 0x50000 (320 KiB), indicado pelo script como opção para QEMU. Não assumir que toda a memória está livre ou que essa configuração será válida no hardware físico.

O script de aplicação usa:

- `ENTRY(_start)`;
- `__stack = ORIGIN(dram_seg) + LENGTH(dram_seg)`, resultando no endereço inicial de stack 0x40000000 (limite superior exclusivo);
- `__MIN_STACK_SIZE = 0x1000` (4 KiB);
- seção de vetores em IRAM, incluindo vetores de janelas de registradores, interrupções, exceções e reset;
- seção de código denominada `text`, incluindo seções de entrada `.literal`, `.text`, `.init`, `.fini` e variantes;
- seções de dados constantes, arrays de inicialização/destruição, dados inicializados, BSS e símbolos de fim;
- asserção para reservar espaço mínimo entre o fim dos dados e o topo da stack.

Os segmentos carregáveis do ELF de teste foram inspecionados, conforme a seção 10; não presumir o posicionamento de outros ELFs apenas por observar o script. Não copiar integralmente a infraestrutura fornecida: a ideia é entender o necessário e construir uma implementação própria.

## 6. Onde continuar (próxima tarefa)

O teste Hello World já passou. A última etapa concluída foi examinar `memory.elf.ld` e `app.elf.ld`. A inspeção inicial de `../hello/main.elf` identificou o entry point e os segmentos. Continuar a análise com:

```sh
xtensa-esp32-elf-readelf -h main.elf
xtensa-esp32-elf-readelf -lW main.elf
xtensa-esp32-elf-objdump -d --disassemble=_start main.elf
```

Executar esses comandos no diretório `../hello` para aprofundar a análise.

Analisar:

1. Entry point do ELF (campo `e_entry`) e símbolo `_start`.
2. Segmentos `PT_LOAD`, endereços virtual/físico e tamanhos em arquivo/memória.
3. Instruções do startup, até identificar estabelecimento de estado do core, stack e chamada de código C; seguir os destinos de branches/calls se necessário.
4. Qual ABI Xtensa o GCC está utilizando por padrão e as implicações para nosso startup (windowed vs. call0).
5. O papel dos literal pools e alinhamentos requeridos.
6. Quais ações são realizadas pelo carregador do QEMU e quais pelo runtime.

Depois, discutir e implementar em pequenos passos:

- um ELF mínimo com linker script explícito e sem os specs;
- entry point/startup Assembly próprio, preferencialmente validado pelo GDB antes de chamar C;
- stack e inicialização necessárias pela ABI;
- inicialização de `.bss` e tratamento de `.data` coerentes com a forma de carregamento; não presumir que copiar dados de flash é necessário em um ELF carregado em RAM;
- chamada de `main`, destino após retorno, e validação;
- primeira saída por UART mapeada em memória, sem exigir semihosting no SDK final.

Usar `-nostdlib` (ou opções mais específicas quando justificadas) para excluir startup e bibliotecas automáticos no primeiro teste próprio. Isso também exclui libgcc: se o código usar operações que requerem rotinas auxiliares, decidir explicitamente como lidar com elas.

Não implementar todas as etapas de uma vez. Não assumir previamente a forma do startup, clock, organização do BSP, sistema de build, multicore ou tratamento de interrupções. O próximo marco é entender a execução existente e validar nossa própria sequência mínima.

## 7. Referências

- Documentação do QEMU para ESP32: https://github.com/espressif/esp-toolchain-docs/tree/main/qemu/esp32
- Aplicações ELF sem ESP-IDF: https://github.com/espressif/esp-toolchain-docs/blob/main/gcc/build-and-run-native-app.md
- QEMU da Espressif: https://github.com/espressif/qemu
- Toolchain da Espressif: https://github.com/espressif/crosstool-NG
- Ferramentas e versões: https://docs.espressif.com/projects/esp-idf/en/latest/esp32/api-guides/tools/idf-tools.html

## 8. Build inicial e backlog

O projeto possui uma configuração CMake inicial para C e Assembly, com toolchain Xtensa ESP32, avisos comuns de compilação e a função `add_application`. A aplicação `hello` contém um `main` mínimo. O build usa temporariamente os specs `sim.elf.specs` e `sys.qemu.specs` da toolchain; ainda não há startup ou linker script próprios.

A configuração e compilação foram validadas com GCC 16.2.0; o `hello` atual foi executado no QEMU com semihosting e imprimiu `Hello, World!`. O backlog está em `docs/backlog/`, com diretórios para tarefas e arquivos concluídos. CTest e Doxygen permanecem pendentes.

No ELF anterior em `../hello`, o entry point e `_start` estão em `0x400784dc`; há segmentos carregáveis em `0x3fff0000` e `0x40078000`. O código de `main` apresenta instruções da ABI windowed. A análise inicial do startup e a confirmação da ABI padrão estão registradas na seção 10; a investigação não está concluída.

As aplicações são carregadas em `application/CMakeLists.txt`: cada diretório imediato com `CMakeLists.txt` próprio é carregado por ele; caso contrário, `add_application` cria um target com o nome do diretório a partir dos seus sources. Esta prioridade também se aplica a futuros carregadores semelhantes. Configurações específicas de componentes podem ficar em arquivos `<nome-da-pasta>.meta.cmake`.

No CMake, funções auxiliares usadas por outras funções recebem prefixo `_`. Verificações de consistência e suas mensagens ficam em funções de `sanity.cmake`: falhas interrompem a configuração com `message(FATAL_ERROR ...)`, enquanto avisos usam mensagens sem retornar status de falha.

As regras de organização incluem sources em diretórios `src`, headers em `inc` e testes em `tst`. Pastas `common` contêm apenas headers e geram somente bibliotecas interface; código com sources pertence a `libs`. A verificação de conteúdo de `common` e a de aninhamento de `src`, `inc` e `tst` ocorrem no início da configuração CMake.

A skill `embsdk-pipeline`, em `/home/kaizer/.codex/skills/embsdk-pipeline/`, deve ser usada sempre ao preparar um merge request. Scripts para verificar as regras em todo pipeline do futuro CI ainda estão planejados. As coding guidelines e a análise estática para validá-las ainda serão definidas. Essas tarefas estão no backlog.

O pipeline de merge request verifica a main remota em workspace temporário: comandos Git que alteram o repositório original ou o remoto são proibidos. Se a branch estiver desatualizada, Gabriel precisa sincronizá-la fora do pipeline antes da continuação. Testes por presets, análise estática e Doxygen dependem de infraestrutura ainda pendente.

A plataforma é selecionada na configuração com `-DPLATFORM=esp32_wroom`; a ausência ou uma plataforma desconhecida interrompe a configuração. O `main.cmake` da plataforma declara seu nome, seleciona a toolchain antes de `project()` e carrega `platform.cmake`. A DSL inicial registra cores e o boot escolhido; a seleção efetiva de componentes permanece pendente.

O `CMakePresets.json` contém uma base comum e o preset `esp32-wroom` para configuração e build. Ainda não há presets de teste.

A configuração documentada deve sempre usar `cmake --fresh --preset esp32-wroom`; `--fresh` requer CMake 3.24 ou superior. Os comandos de build e execução manual no QEMU estão no README principal.

## 9. Preferências e decisões de trabalho

- Fazer somente o solicitado; discutir acréscimos e mudanças de arquitetura antes de implementá-los. Um pedido de esboço não autoriza aplicar alterações.
- Manter comentários pontuais: descrever funções, documentar decisões relevantes e comentar outros pontos quando solicitado. Exceções a padrões devem ter um comentário anterior com `ACCEPTED` e uma descrição; `TODO` é permitido. Consultar Gabriel antes de introduzir outras flags. Doxygen está planejado.
- O carregamento padrão de diretórios usa funções CMake; quando houver `CMakeLists.txt` próprio, ele tem prioridade. Metadados opcionais usam `<nome-da-pasta>.meta.cmake` e sintaxe CMake.
- O backlog fica em `docs/backlog` e tem três níveis: epic, task e subtask. Cada epic pertence a um milestone; o primeiro milestone é Infrastructure. Os epics ficam em arquivos em `tasks/`, com `archived/` para arquivos concluídos, sem acrescentar níveis de diretórios.
- Nunca executar comandos Git que alterem o repositório local ou remoto, como commit, push, fetch, merge ou rebase; comandos de leitura e clones em áreas temporárias são permitidos.
- A arquitetura inicial de seleção e descrição de plataforma está registrada em `docs/decisions/0002-platform-build.md`. Cada preset deve usar um diretório de build próprio, com hífens convertidos em sublinhados; o preset atual usa `build_esp32_wroom`.

## 10. Inspeção do startup da toolchain

Em `../hello/main.elf`, `readelf` confirmou entry point `_start` em `0x400784dc` e dois segmentos `PT_LOAD`: RW em `0x3fff0000` (arquivo `0x144`, memória `0x330`) e RX em `0x40078000` (arquivo e memória `0x1b46`). O GCC informa `-mabi=windowed` habilitada por padrão.

O disassembly mostra `_start` configurando interrupções, janelas de registradores e `VECBASE`, separando o caminho dos cores, preparando a stack, executando chamadas ao simulador, configurando `PS` e `CPENABLE`, chamando `__clibrary_init`, `main` e `exit`. Em QEMU/GDB com `-S`, o PC inicial observado foi `0x40000400`, e a execução alcançou o startup; antes do ajuste de stack, `a1` era zero, e depois era `0x3fffff80`, mantido até a entrada em `main`. O runtime carregou `__stack = 0x40000000` e subtraiu `0x80` após uma `simcall`.

O significado exato de cada `simcall`, o caminho inicial até `_start`, a inicialização de BSS e as responsabilidades específicas do carregador ainda precisam de investigação. O GDB avisou que `../hello/main.c` é mais recente que o ELF; as conclusões são sobre o binário inspecionado.

A toolchain ESP32 declara `-mabi=windowed` explicitamente para C e Assembly; a opção também é usada na linkagem de executáveis C pelo driver GCC.

O boot será organizado em `boot/xtensa_lx6/`, com `common/inc`, `xtensa_lx6_qemu` e `xtensa_lx6_physical`. As implementações e sua seleção ainda serão definidas.

Um source de referência anteriormente colocado em `boot/xtensa_lx6/xtensa_lx6_qemu/ref/crt1-sim.S` foi obtido do Newlib upstream (espelho `mirror/newlib-cygwin`, commit `42fc2fa37c5995b642d128705cc67316bf9254b7`, caminho `libgloss/xtensa/crt1-sim.S`), com aviso de licença preservado. Não foi confirmado que corresponda exatamente à versão usada para gerar o objeto instalado. Não está integrado ao build; uma tentativa de compilação com a instalação local falhou por ausência de headers internos Xtensa/libgloss.

A análise do `crt1-sim.S` de referência revelou uma incompatibilidade aparente com o linker script instalado: o código interpreta `[__bss_start, _end)` como tabela de pares de endereços, mas `app.elf.ld` define esses símbolos delimitando a própria `.bss`. O disassembly do ELF anterior apresenta a mesma sequência. A causa e os efeitos ainda não foram confirmados; não assumir que esse loop zera a `.bss` corretamente.

### Verificação do loop de BSS no QEMU

No ELF `../hello/main.elf`, o GDB mostrou as primeiras palavras da `.bss` zeradas já na pausa inicial do QEMU, antes de `_start`. Na primeira `simcall` do loop, `a3=0`, `a4=0`, `a5=0`; na última, o loop já havia lido uma palavra em `_end` e avançado `a6` para `0x3fff0334`, além do fim `0x3fff0330`. Em execução separada, escrevendo pelo GDB um par de endereços artificial no começo da `.bss`, a `simcall` zerou os quatro bytes apontados, confirmando a interpretação como tabela. Isso não prova qual etapa inicial zerou toda a `.bss` nem como o código se comportaria com conteúdo arbitrário; a incompatibilidade com o linker script permanece.

O carregador `boot/CMakeLists.txt` usa `add_lib`, mas ainda não está integrado ao build: não há implementação de boot selecionada ou compilável. Uma futura hierarquia de simuladores poderá declarar compatibilidade e reutilização de boots.

O pipeline de merge request deve verificar a simetria do build system; desvios precisam ser acordados com Gabriel e documentados no código com comentário `ACCEPTED` acima do trecho.

No início da configuração CMake, antes de `project()`, os diretórios `common` de código são verificados recursivamente: sources com extensões `.c`, `.s`, `.S` e `.asm` são rejeitados; outros arquivos são permitidos. `cmake/common` e diretórios locais de build, Git e venv na raiz não são examinados. Um arquivo inválido causa erro fatal; esta verificação não cria targets `INTERFACE` nem configura o boot.

Na verificação de simetria do build system, o pipeline também deve analisar condições baseadas em nomes ou padrões específicos. A verificação de `common` por uma lista específica de extensões de source é uma regra acordada e marcada com `ACCEPTED`.

Gabriel aprovou o formato de esboços com blocos `text`, linhas adicionadas prefixadas por `+`, removidas por `-` e linhas reais de contexto antes e depois, preservando a formatação original. Esboços são propostas e não autorizam alterações por si só.

O `crt0.S` de QEMU voltou a reservar espaço e obter `argc`/`argv` por `simcall`. Foi criada uma variante inicial em `physical/src/crt0.S`, sem a lógica de `argc`/`argv` do simulador, passando zero para ambos. As variantes ainda não estão integradas ao build nem validadas como boot físico.

`add_lib` cria uma biblioteca estática com o nome do diretório e o alias `embsdk::<nome>`, a partir de sources em `src/`. A descoberta de componentes ainda não está implementada; metadados podem declarar dependências com comandos CMake. O carregador de boot continua separado e não está integrado ao build.

Está planejado permitir scripts de análise e checagem antes e depois das etapas de configure, geração, preprocessamento, compilação e linkagem. A implementação e a semântica de cada etapa ainda serão definidas. A análise futura de dependências possivelmente não utilizadas deve considerar declarações em todo o build system, não apenas em metadados.

As funções `add_application` e `add_lib` carregam opcionalmente `<nome-da-pasta>.meta.cmake` depois de criar o target, expondo seu nome real como `TARGET` no escopo do carregamento. Outros arquivos `*.meta.cmake` na mesma pasta geram warning e não são carregados. O tratamento de `common` ainda não está integrado.

Durante a configuração, o build rejeita diretórios `src`, `inc` ou `tst` aninhados sob um diretório que já contenha uma pasta do mesmo tipo, seja dentro dela ou em outra subpasta. Componentes irmãos podem possuir suas próprias pastas. A verificação é independente para cada um dos três nomes.

A DSL inicial oferece `core(nome BOOT target)`: a plataforma `esp32_wroom` declara `core_0` com boot `xtensa_lx6_qemu`. A declaração registra propriedades, mas ainda não cria targets nem seleciona ou liga o boot.

## 11. Planejamento de componentes e imagens

- A intenção é que `add_lib(caminho RECURSIVE)` percorra grupos de componentes, respeite `CMakeLists.txt` próprio, trate `common` separadamente e crie apenas os componentes selecionados pelas propriedades da plataforma. A opção `RECURSIVE` descobre e filtra bibliotecas pela lista de componentes selecionados; sua integração ao build principal ainda está pendente.
- `common` deverá gerar uma biblioteca `INTERFACE` com target derivado do caminho completo; outros componentes usam o nome da pasta e alias `embsdk::`. A função `add_common` foi implementada e é usada na descoberta recursiva para os grupos com componentes selecionados; sua integração ao build principal ainda está pendente. Uma HAL conceitual pode ter `.c` e ser biblioteca normal.
- Metadados de componente são opcionais, ficam junto de `src/` e `inc/` e se chamam `<nome-da-pasta>.meta.cmake`. Um nome divergente gera warning. O arquivo usa CMake e recebe `TARGET` no escopo do carregador. A regra também é desejada para `common`, mas ainda não foi integrada ali. Dependências devem ser declaradas explicitamente; inferência por HAL padrão é uma ideia futura.
- A plataforma descreve seus cores, drivers e serviços. Cada core terá componentes associados e uma ou mais imagens de aplicação ou teste, com dependências do core e da plataforma. A associação e a seleção ainda precisam ser implementadas; a quantidade de aplicações por core permanece em aberto.
- A intenção é compartilhar o build e o binário quando declarações representarem a mesma imagem. A equivalência deve considerar tudo que afeta o artefato, incluindo sources, dependências, opções e linkagem; o algoritmo ainda não foi definido. Compartilhar uma imagem não implica eliminar execuções de teste com entradas ou verificações diferentes.
- O contrato proposto para aplicações é `int main(void)`, sem `argc` e `argv`; a remoção da lógica de argumentos dos startups e a política após retorno de `main` ainda não foram implementadas. Uma biblioteca de adaptação para a libc, incluindo `_exit`, poderá ser discutida mais tarde.

O backlog foi atualizado com o epic de build system e as pendências recentes de descoberta, `common`, seleção de boot, imagens e bootstrap.

`add_common` cria uma biblioteca `INTERFACE` com nome derivado do caminho, alias `embsdk::`, diretório `inc` e metadado opcional. É chamada pela descoberta recursiva nos grupos com componentes selecionados.

`core(... BOOT ...)` adiciona o boot à lista global de componentes selecionados; `add_lib(... RECURSIVE)` percorre grupos e cria apenas bibliotecas selecionadas, carregando `common` dos grupos correspondentes e respeitando `CMakeLists.txt` próprio para componentes selecionados. Foram validados casos sintéticos com múltiplos cores, seleção, common e carregamento customizado. A integração de `boot` ao projeto foi testada em cópia temporária: a configuração passa, mas a compilação de `crt0.S` falha por ausência de headers internos Xtensa. A origem desses headers e a integração do startup ainda precisam ser discutidas; o build principal continua com o startup da toolchain.

### Headers do `crt0.S`

Na toolchain instalada, `xtensa/config/core-isa.h` existe, mas fora da construção de libc/libgloss usa `#include_next` para uma versão não encontrada. O compilador fornece `__XCHAL_HAVE_FP=1` e `__XCHAL_HAVE_DFP=0` para o ESP32. `xtensa/corebits.h` e `syscalls.h` não foram encontrados na instalação; versões estão em `libgloss/xtensa/include/` do Newlib upstream (commit `42fc2fa37c5995b642d128705cc67316bf9254b7`). Nesse source, `PS_UM=0x20`, `PS_WOE=0x40000`, `SYS_argc=1000`, `SYS_argv_size=1001`, `SYS_argv=1002`; esses valores coincidem com os operandos observados no ELF de teste, sem confirmar a versão exata do source usado para construí-lo.

Em teste temporário, os dois headers upstream e um header mínimo que mapeia as macros de FP fornecidas pelo compilador permitiram compilar o `crt0.S` do QEMU. Isso valida apenas a montagem, não a linkagem ou a execução. Nenhum desses headers foi incorporado ao projeto; a abordagem para disponibilizar as definições ainda será discutida.

### Identificação do source da release da toolchain

A configuração `samples/xtensa-esp-elf/crosstool.config` da release `esp-16.2.0_20261109` aponta para `espressif/newlib-esp32`, ref `esp-4.6.0_20261109` (commit consultado `76c41acb9497be7983108f00b4e2b8237853cd75`). O `app.elf.ld` dessa ref é idêntico byte a byte ao instalado. O source `libgloss/xtensa/crt1-sim.S` dessa ref contém o loop de BSS por tabela observado no objeto instalado.

Em diretório temporário, o source dessa ref foi compilado com o GCC instalado, headers `libgloss/xtensa/include/xtensa/corebits.h` e `syscalls.h` da mesma ref, `-D_LIBGLOSS` e `-mlongcalls`. As seções `.text`, `.literal` e `.data` do objeto resultante coincidiram byte a byte com as do `crt1-sim.o` instalado. Isso não verifica todas as seções nem prova a identidade do build completo. `-D_LIBGLOSS` foi usado somente para investigar o header instalado; não foi adotado como configuração do SDK. Os headers não foram adicionados ao repositório.

Na configuração ESP32, uma comparação do `core-isa.h` instalado com as macros predefinidas do GCC (pré-processamento Assembly) mostrou 10 macros `XCHAL_*` expostas pelo caminho `_LIBGLOSS`; todas têm equivalentes `__XCHAL_*` fornecidas pelo compilador. Foram observadas 54 macros predefinidas com prefixo `__XCHAL_`. Essa comparação se limita à toolchain e ao modo examinados; o ramo normal do header espera outro `core-isa.h` via `#include_next`.

### Dependências externas

`add_external(nome::target)` registra dependências sem duplicação; `_resolve_externals` carrega suas definições ao final do configure, inclusive registros acrescentados durante a resolução. A definição de `newlib::xtensa` fixa a revisão correspondente à toolchain e fornece os headers internos da libgloss por target de interface. O download é feito somente se o cache persistente da revisão estiver incompleto; o arquivo baixado tem SHA-256 verificado. O metadado do boot QEMU declara essa dependência.

Os startups QEMU e physical não incluem mais `core-isa.h`; usam diretamente `__XCHAL_HAVE_FP` e `__XCHAL_HAVE_DFP` fornecidas pelo compilador. O boot physical não usa `syscalls.h`, mas ainda precisa de `corebits.h`. Os dois foram compilados isoladamente; apenas o boot QEMU foi integrado e executado no build principal.

Uma possibilidade futura é derivar o nome real do target externo a partir do nome registrado, por exemplo `newlib::xtensa` para `newlib_xtensa`, e disponibilizá-lo à definição da dependência. Por enquanto, os nomes continuam declarados explicitamente em `cmake/dependencies/newlib/xtensa.cmake`.

### Associação inicial de aplicações ao boot

O build carrega `boot/` antes de `application/` e, após resolver dependências externas, associa as aplicações registradas por `add_application` ao boot do único core da plataforma. Essa etapa rejeita configurações com zero ou mais de um core; requisitos de periféricos, múltiplos cores, testes e deduplicação de imagens ainda não são tratados. A linkagem usa `-nostartfiles` e solicita `_start` ao linker para usar o startup da biblioteca selecionada, preservando os specs e bibliotecas atuais. No preset `esp32-wroom`, o `hello` compilou, o ELF apresentou o loop de BSS do startup do SDK e a execução no QEMU imprimiu `Hello, World!`.

Aplicações, testes e componentes deverão declarar dependências de componentes ou targets CMake de bibliotecas. As camadas de drivers e serviços ainda não estão integradas ao build.

### Alternativas para boot e imagens

Foram discutidos dois desenhos, sem decisão de migrar a implementação atual:

- **Boot ligado à aplicação:** cada ELF contém o boot, a inicialização do ambiente C e a aplicação. A plataforma seleciona o boot por core. A implementação atual usa esse modelo para um único core e executou o `hello` no QEMU. Para múltiplos cores, ainda seria necessário definir como combinar boots e pontos de entrada; foi discutida a possibilidade de compartilhar imagens com configurações equivalentes.
- **Boot e aplicação em ELFs separados:** cada core teria um ELF de boot e uma imagem de aplicação própria, com regiões de memória definidas pelos linker scripts. O boot prepararia o core e transferiria o controle para a entrada da aplicação; o inicializador da aplicação prepararia seu ambiente C, chamaria `main` e trataria o retorno. Os scripts precisariam estabelecer um contrato de endereços e os artefatos precisariam ser carregados sem sobreposição. O carregamento no QEMU, a inicialização do segundo core e o comportamento de encerramento continuam a investigar. Essa alternativa não foi implementada.
