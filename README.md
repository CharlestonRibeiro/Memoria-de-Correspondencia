# Memória de Correspondência

Jogo da memória voltado para **estudo e revisão de conteúdo**, onde cada par de cartas representa uma correspondência entre dois conceitos — pergunta/resposta, termo/definição, artigo/conteúdo, conceito/exemplos, entre outros.

Desenvolvido em **Flutter** para desktop, com foco em uso para concursos públicos e revisão de matérias jurídicas.

---

## Plataformas

| Plataforma | Status | Observação |
|------------|--------|------------|
| Windows | ✅ Suportado | Plataforma principal — build e testes realizados aqui |
| Linux | 🔧 Compatível | Requer build em máquina Linux com CMake, GTK 3 e Ninja. O `file_picker` exige `zenity` ou `kdialog` instalado |
| macOS | 🔧 Compatível | Requer build em máquina macOS com Xcode instalado |

---

## Funcionalidades

### Jogo
- [x] Grade de cartas embaralhadas a cada nova partida
- [x] Pares corretos permanecem virados no tabuleiro
- [x] Contador de tentativas (erros e acertos)
- [x] Cronômetro por partida
- [ ] Filtrar partida por matéria (escolher qual matéria jogar)

### Pares personalizados
- [ ] Criar pares do tipo: pergunta ↔ resposta, termo ↔ definição, artigo ↔ conteúdo, conceito ↔ exemplos
- [ ] Suporte a texto simples, **negrito**, listas e quebras de linha
- [ ] Suporte a imagens nas cartas
- [ ] Ao criar um par, obrigatoriamente vincular a uma matéria
- [ ] Filtrar a lista de pares por matéria durante a edição
- [ ] Exibir visualmente a matéria no verso da carta (cor da matéria)

### Matérias
- [x] Criar matéria com nome, cor e ícone opcionais
- [x] Editar nome, cor e ícone de uma matéria
- [x] Excluir matéria — ao excluir, escolher entre excluir os cards junto ou movê-los para outra matéria
- [x] Listar matérias em ordem alfabética ou por data de criação
- [x] Exibir contagem de pares por matéria (ex.: `Direito Constitucional → 24 pares`)
- [ ] A cor da matéria é aplicada no verso de todos os cards pertencentes a ela

### Persistência e portabilidade

O app roda localmente no desktop e todos os dados criados pelo usuário (matérias, pares) são salvos automaticamente no dispositivo, em `Documentos/memoria_correspondencia/data.json`. Nenhuma conexão com internet é necessária.

Além do armazenamento local, o app oferece portabilidade total da base de dados:

**Exportar**
- O usuário pode exportar toda a base — matérias e pares — a qualquer momento para um arquivo `.json`
- O arquivo exportado é legível, pode ser versionado, compartilhado ou usado como backup

**Importar**
- O app aceita um arquivo exportado anteriormente como fonte de dados externa
- Útil para restaurar um backup, migrar entre computadores ou receber uma base pronta de outra pessoa
- Ao importar, o usuário escolhe entre **substituir** a base atual ou **mesclar** com o que já existe localmente

---

## Tecnologias

- [Flutter](https://flutter.dev) 3.41+ — framework UI multiplataforma
- [Dart](https://dart.dev) 3.11+ — linguagem de programação
- [Provider](https://pub.dev/packages/provider) — gerenciamento de estado (MVVM)
- [path_provider](https://pub.dev/packages/path_provider) — acesso ao sistema de arquivos local
- [uuid](https://pub.dev/packages/uuid) — geração de IDs únicos
- [file_picker](https://pub.dev/packages/file_picker) — seleção de arquivos para import/export

---

## Como rodar

**Pré-requisitos:** Flutter 3.41+ com suporte a desktop habilitado.

```bash
# Clone o repositório
git clone https://github.com/CharlestonRibeiro/Memoria-de-Correspondencia.git
cd Memoria-de-Correspondencia

# Instale as dependências
flutter pub get

# Windows
flutter run -d windows

# Linux (requer build em máquina Linux)
flutter run -d linux

# macOS (requer build em máquina macOS com Xcode)
flutter run -d macos
```

---

## Estrutura do projeto

Arquitetura oficial Flutter em três camadas: **UI → ViewModel → Data**.

```
lib/
├── main.dart
├── data/
│   ├── models/
│   │   ├── card_model.dart        # Carta de jogo (runtime)
│   │   ├── subject_model.dart     # Matéria
│   │   └── pair_model.dart        # Par de correspondência
│   ├── repositories/
│   │   ├── card_repository.dart   # Baralho de jogo
│   │   ├── subject_repository.dart
│   │   └── pair_repository.dart
│   └── services/
│       └── local_storage_service.dart  # Leitura/escrita JSON + export/import
├── viewmodels/
│   ├── game_viewmodel.dart        # Lógica de estado do jogo
│   └── subject_viewmodel.dart     # Lógica de estado das matérias
└── ui/
    ├── app_shell.dart             # Navegação lateral (sidebar)
    ├── game/
    │   ├── game_screen.dart
    │   └── widgets/
    │       └── memory_card.dart   # Carta com animação 3D de flip
    └── subjects/
        ├── subjects_screen.dart   # Lista de matérias com CRUD
        └── subject_form_screen.dart  # Formulário criar/editar matéria
```

Cada nova feature terá seu próprio repositório em `data/repositories/`, modelo em `data/models/` e viewmodel em `viewmodels/`.

---

## Licença

MIT
