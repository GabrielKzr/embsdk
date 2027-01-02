# Epic — Bootstrap do ESP32

Milestone: Infrastructure

- [ ] Analisar o startup e o ELF de teste da toolchain.
- [ ] Desenvolver e validar startup e linker script próprios em etapas.
  - [ ] Definir os limites e o alinhamento da `.bss` e validar sua inicialização.
  - [ ] Definir o contrato `int main(void)` e o comportamento após seu retorno.
  - [ ] Substituir o startup automático da toolchain e validar o ELF no QEMU/GDB.
  - [ ] Investigar e implementar a inicialização do segundo core em etapa posterior.
- [ ] Implementar saída pela UART.
- [ ] Avaliar uma biblioteca de adaptação para a libc, incluindo o comportamento de `_exit`.
