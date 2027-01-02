# Epic — Build system

Milestone: Infrastructure

- [ ] Implementar descoberta recursiva de componentes em `add_lib`.
  - [ ] Respeitar `CMakeLists.txt` próprio e a regra de diretórios `src`, `inc` e `tst`.
  - [ ] Criar somente os componentes selecionados pelas propriedades da plataforma.
- [ ] Criar targets `INTERFACE` para diretórios `common`.
  - [ ] Derivar o nome do target do caminho completo e carregar o metadado opcional.
- [ ] Associar imagens de aplicação e teste aos cores e aos componentes da plataforma.
  - [ ] Definir e implementar a seleção e a linkagem do boot para cada imagem.
  - [ ] Definir a quantidade de aplicações permitidas por core.
- [ ] Definir e implementar a identificação de imagens equivalentes para compartilhar builds e binários.
  - [ ] Preservar execuções de teste distintas quando suas entradas ou verificações forem diferentes.
- [ ] Avaliar uma hierarquia de compatibilidade e reutilização de boots entre simuladores.
