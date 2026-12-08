# Catálogo de Produtos: CRUD com consumo de API REST em Flutter

**Autor:** Otávio de Queiroz Franco<br>
**Curso:** Sistemas de Informação, Instituto Federal Goiano, Campus Urutaí<br>
**Professor:** Prof. Dr. Júnio César de Lima<br>
**Data:** dezembro de 2026

<img src="screenshots/01_lista.png" width="200"> <img src="screenshots/04_categorias.png" width="200"> <img src="screenshots/05_resumo.png" width="200"> <img src="screenshots/02_validacao.png" width="200">

---

## Resumo

Este trabalho apresenta o desenvolvimento de um aplicativo móvel em Flutter para gerenciar um catálogo de produtos por meio de uma API REST pública. O objetivo foi aplicar, em um único projeto, os conceitos estudados na disciplina: consumo de API com operações CRUD, navegação entre telas, abas, listas dinâmicas, gerenciamento de estado com Provider, arquitetura MVVM, validação de formulários e persistência local. O aplicativo foi construído em camadas (View, ViewModel, Repository e Service) e permite cadastrar, listar, editar e excluir produtos, além de agrupá-los por categoria e mostrar um resumo do estoque. A avaliação foi feita com 10 testes automatizados (unidade e widget), que passaram, e com um teste ponta a ponta no navegador contra a API real, que confirmou as quatro operações e a recuperação dos dados após recarregar o aplicativo. Os resultados mostram que a separação em camadas deixou a interface simples e a lógica testável sem depender da rede.

**Palavras-chave:** Flutter. API REST. CRUD. MVVM. Provider.

---

## 1 Introdução

### 1.1 Contexto e problema

A maioria dos aplicativos móveis não guarda todos os dados no próprio aparelho: eles buscam e enviam informações para um servidor por meio de uma API. Quando o aplicativo cresce e passa a criar, alterar e apagar dados remotos, controlar tudo com `setState()` dentro das telas mistura a lógica de negócio com a interface, dificulta a manutenção e impede que outras telas sejam avisadas das mudanças.

O problema tratado aqui é: **como organizar um aplicativo Flutter que faz CRUD em uma API REST de forma que a interface continue simples, o estado fique consistente entre as telas e os dados de entrada sejam validados antes de chegar ao servidor?**

### 1.2 Objetivos

**Objetivo geral:** desenvolver um aplicativo Flutter de catálogo de produtos que consuma uma API REST e realize as quatro operações CRUD, aplicando a arquitetura MVVM e o gerenciamento de estado com Provider.

**Objetivos específicos:**

1. Consumir uma API REST com o pacote `http`, usando GET, POST, PUT e DELETE e tratando os códigos de status.
2. Organizar o código nas camadas View, ViewModel, Repository e Service.
3. Compartilhar o estado entre as telas com `ChangeNotifier` e Provider.
4. Usar abas (`TabBar`) e listas (`ListView.builder`) para apresentar os dados de formas diferentes.
5. Validar o formulário de cadastro e edição com `Form` e `TextFormField`.
6. Persistir no aparelho, com `shared_preferences`, a informação necessária para recuperar os produtos.
7. Verificar o funcionamento com testes automatizados e com um teste no navegador contra a API real.

### 1.3 Justificativa

Um CRUD completo é o cenário mais comum em aplicativos comerciais e reúne, em um caso só, todos os pontos em que um projeto costuma ficar desorganizado: chamadas assíncronas, tratamento de erros, estado compartilhado e entrada de dados do usuário. Por isso ele serve bem para avaliar se a arquitetura proposta resolve o problema descrito.

---

## 2 Referencial teórico

**API REST, HTTP e JSON.** Em uma API REST cada recurso tem um endereço (URL) e as ações são feitas com os verbos do HTTP: GET para ler, POST para criar, PUT para atualizar e DELETE para excluir. O servidor responde com um código de status (por exemplo, 200 para sucesso e 404 para recurso não encontrado) e com os dados em JSON. No Dart, `jsonEncode()` e `jsonDecode()` convertem entre JSON e objetos.

**Programação assíncrona.** Uma requisição de rede demora. Para a tela não travar, o Dart representa o resultado como um `Future`, e as palavras-chave `async` e `await` permitem esperar a resposta sem bloquear a interface.

**Gerenciamento de estado com Provider.** Um `ChangeNotifier` guarda um estado e chama `notifyListeners()` quando ele muda. O pacote Provider coloca esse objeto na árvore de widgets (`ChangeNotifierProvider`), e as telas o leem com `context.watch()` (reconstrói quando muda), `context.read()` (só acessa) ou `Consumer`.

**Arquitetura MVVM.** O padrão Model-View-ViewModel separa a tela (View) da lógica (ViewModel) e dos dados (Model). No Flutter, a camada de dados se divide em *Service*, que só conversa com a fonte externa, e *Repository*, que é a fonte única da verdade de cada tipo de dado. O estado flui dos dados para a tela, e os eventos do usuário fazem o caminho inverso (fluxo unidirecional).

**Navegação, abas e listas.** `Navigator.push` abre uma nova tela e `Navigator.pop` volta, podendo devolver um valor. As abas usam `DefaultTabController`, `TabBar` e `TabBarView`. Listas longas são montadas sob demanda com `ListView.builder`, e `Dismissible` permite excluir um item arrastando.

**Validação de formulários.** Um `Form` com uma `GlobalKey<FormState>` agrupa campos `TextFormField`. Cada campo recebe uma função `validator` que devolve a mensagem de erro ou `null`, e `validate()` confere todos de uma vez.

**Persistência local.** O `shared_preferences` guarda pequenos dados em pares chave-valor no aparelho (no navegador, no `localStorage`), que continuam disponíveis depois que o aplicativo é fechado.

---

## 3 Metodologia

### 3.1 Tipo de trabalho

Trata-se de uma pesquisa aplicada, com o desenvolvimento de um protótipo funcional. O desenvolvimento foi incremental, camada por camada (modelo, serviço, repositório, ViewModel e telas), e cada etapa foi verificada antes da seguinte.

### 3.2 Materiais

| Ferramenta | Versão | Uso no projeto |
|---|---|---|
| Flutter SDK | 3.47.8 (stable) | Framework do aplicativo |
| Dart | 3.13.7 | Linguagem |
| `http` | ^1.6.0 | Requisições à API |
| `provider` | ^6.1.5+1 | Ligação entre ViewModel e telas |
| `shared_preferences` | ^2.5.6 | Persistência local dos ids |
| `flutter_test` | do SDK | Testes de unidade e de widget |
| Google Chrome | 158 | Execução da versão web e teste ponta a ponta |
| Playwright | 1.65.2 | Automação do teste ponta a ponta no navegador |

### 3.3 API utilizada

Foi usada a API pública [restful-api.dev](https://restful-api.dev), escolhida por ser gratuita, não exigir cadastro, aceitar CORS (funciona também na versão web) e **gravar de verdade** os dados enviados. Em APIs apenas simuladas, como a JSONPlaceholder, um produto criado não pode depois ser editado, porque o servidor não o guarda.

| Operação | Método e endpoint | Corpo | Resposta esperada |
|---|---|---|---|
| Listar | `GET /objects?id={id1}&id={id2}...` | — | 200 e lista de objetos |
| Cadastrar | `POST /objects` | JSON do produto | 200 e objeto criado com `id` |
| Editar | `PUT /objects/{id}` | JSON do produto | 200 e objeto atualizado |
| Excluir | `DELETE /objects/{id}` | — | 200 |

Cada produto é guardado no formato da API:

```json
{
  "id": "ff808181a2289a8e01a255e3cd1761cc",
  "name": "Fone Bluetooth",
  "data": { "preco": 179.9, "quantidade": 3, "categoria": "Eletrônicos" }
}
```

A API tem duas características que influenciaram o projeto:

1. A listagem pública (`GET /objects` sem parâmetros) mostra só objetos de exemplo, e não os criados pelos usuários. Por isso o aplicativo guarda no aparelho, com `shared_preferences`, os ids dos produtos que cadastrou e busca esses ids na listagem.
2. Cada usuário tem um limite de 50 requisições por dia. Por isso, depois de cadastrar, editar ou excluir, o aplicativo atualiza a lista com a própria resposta da API, em vez de buscar tudo de novo.

### 3.4 Requisitos

**Funcionais**

| Código | Descrição |
|---|---|
| RF01 | Listar os produtos cadastrados, em ordem alfabética |
| RF02 | Cadastrar um produto com nome, preço, quantidade e categoria |
| RF03 | Editar um produto ao tocar nele |
| RF04 | Excluir um produto pelo ícone de lixeira ou arrastando para a esquerda, com confirmação |
| RF05 | Mostrar os produtos agrupados por categoria |
| RF06 | Mostrar um resumo: total de produtos, unidades, valor do estoque e itens com estoque baixo |
| RF07 | Validar os campos do formulário antes de enviar à API |
| RF08 | Manter os produtos disponíveis depois que o aplicativo é fechado e aberto de novo |

**Não funcionais**

| Código | Descrição |
|---|---|
| RNF01 | Arquitetura MVVM com Provider |
| RNF02 | A tela não trava durante as requisições; o carregamento é indicado na interface |
| RNF03 | Erros de rede ou da API aparecem como mensagens claras, com opção de tentar de novo |
| RNF04 | A lógica pode ser testada sem acesso à internet |

**Regras de validação**

| Campo | Regras |
|---|---|
| Nome | obrigatório; de 3 a 40 caracteres; precisa ter letras; não pode repetir o nome de outro produto |
| Preço | obrigatório; só números (aceita vírgula ou ponto); até 2 casas decimais; maior que zero; até R$ 100.000,00 |
| Quantidade | obrigatória; número inteiro; de 0 a 100.000 |
| Categoria | obrigatória (Eletrônicos, Alimentos, Vestuário, Livros, Casa ou Outros) |

### 3.5 Arquitetura

O aplicativo segue a arquitetura em camadas com MVVM. As setas mostram o caminho do estado (dos dados para a tela) e dos eventos (da tela para os dados):

```mermaid
flowchart LR
    subgraph UI["Camada de interface"]
        V["Views<br/>HomePage, abas e formulário"]
        VM["ProdutoViewModel<br/>(ChangeNotifier)"]
    end
    subgraph DADOS["Camada de dados"]
        R["ProdutoRepository<br/>(fonte única da verdade)"]
        S["ProdutoService<br/>(pacote http)"]
        P[("shared_preferences<br/>ids dos produtos")]
    end
    API[("API REST<br/>restful-api.dev")]

    V -- "eventos: salvar, excluir" --> VM
    VM -- "notifyListeners()" --> V
    VM --> R
    R --> S
    R <--> P
    S <-- "HTTPS + JSON" --> API
```

| Camada | Classe | Responsabilidade |
|---|---|---|
| Model | `Produto` | Estrutura dos dados, `fromJson`/`toJson` e regras simples (estoque baixo, valor em estoque) |
| Service | `ProdutoService` | Monta as requisições GET, POST, PUT e DELETE, confere o código de status e lança exceção em caso de falha; não guarda estado |
| Repository | `ProdutoRepository` | Fonte única da verdade: junta o serviço com os ids salvos no aparelho |
| ViewModel | `ProdutoViewModel` | Estado das telas (`produtos`, `isLoading`, `isSaving`, `errorMessage`), comandos (`carregar`, `salvar`, `remover`) e cálculos das abas |
| View | `HomePage`, `ProdutosTab`, `CategoriasTab`, `ResumoTab`, `ProdutoFormPage` | Só desenham o estado e repassam as ações do usuário |

O fluxo de um cadastro mostra como cada camada participa:

```mermaid
sequenceDiagram
    actor U as Usuário
    participant F as ProdutoFormPage
    participant VM as ProdutoViewModel
    participant R as ProdutoRepository
    participant S as ProdutoService
    participant A as API REST

    U->>F: preenche e toca em "Cadastrar"
    F->>F: validate() confere os campos
    F->>VM: salvar(produto)
    VM-->>F: isSaving = true (botão desabilitado)
    VM->>R: adicionar(produto)
    R->>S: criar(produto)
    S->>A: POST /objects (JSON)
    A-->>S: 200 + produto com id
    S-->>R: Produto
    R->>R: salva o id no shared_preferences
    R-->>VM: Produto
    VM->>VM: adiciona à lista e notifyListeners()
    VM-->>F: null (sem erro)
    F->>U: volta para a lista e mostra "Produto cadastrado"
```

### 3.6 Estrutura do projeto

```
lib/
├── main.dart                         # ChangeNotifierProvider + MaterialApp
├── models/produto.dart               # Model, categorias e fromJson/toJson
├── services/produto_service.dart     # Requisições HTTP
├── repositories/produto_repository.dart  # Fonte da verdade + shared_preferences
├── viewmodels/produto_viewmodel.dart # Estado e comandos (ChangeNotifier)
├── utils/
│   ├── validadores.dart              # Regras de validação do formulário
│   └── formatadores.dart             # Formatação em reais
└── views/
    ├── home_page.dart                # Abas, carregamento e erro
    ├── produtos_tab.dart             # Aba 1: lista com Dismissible
    ├── categorias_tab.dart           # Aba 2: produtos por categoria
    ├── resumo_tab.dart               # Aba 3: indicadores do estoque
    ├── produto_form_page.dart        # Cadastro e edição com Form
    └── widgets/produto_card.dart     # Card do produto e confirmação de exclusão
test/
├── api_falsa.dart                    # API em memória (MockClient) para os testes
├── produto_viewmodel_test.dart       # CRUD, cálculos e erros
├── validadores_test.dart             # Regras de validação e formatação
└── widget_test.dart                  # Formulário e lista na interface
```

### 3.7 Etapas de desenvolvimento

1. Escolha e teste da API com requisições manuais (GET, POST, PUT e DELETE) para conferir formato, códigos de status e limites.
2. Criação do projeto (`flutter create`), dos pacotes (`flutter pub add http provider shared_preferences`) e da permissão de internet no `AndroidManifest.xml`.
3. Implementação do modelo `Produto` e do `ProdutoService`.
4. Implementação do `ProdutoRepository`, com os ids guardados no `shared_preferences`.
5. Implementação do `ProdutoViewModel`, com estado de carregamento, de salvamento e de erro.
6. Implementação das telas: abas, lista, formulário com validação, confirmação de exclusão e mensagens.
7. Testes automatizados e teste ponta a ponta na versão web.

### 3.8 Procedimento de avaliação

- **Análise estática:** `flutter analyze`, com as regras do pacote `flutter_lints`.
- **Testes de unidade e de widget:** `flutter test`. A API foi substituída por uma API falsa em memória (`MockClient`, do próprio pacote `http`), para os testes não dependerem da internet nem gastarem o limite diário.
- **Teste ponta a ponta:** a versão web (`flutter build web`) foi aberta no Chrome com tamanho de tela de celular (412 × 860). Um script de automação cadastrou cinco produtos, abriu as abas, editou um produto, excluiu outro e recarregou a página para conferir se os dados voltavam da API real. As capturas de tela deste documento saíram desse teste.

---

## 4 Resultados

### 4.1 Funcionalidades

| Lista (aba Produtos) | Validação | Cadastro | Aba Categorias |
|---|---|---|---|
| <img src="screenshots/01_lista.png" width="190"> | <img src="screenshots/02_validacao.png" width="190"> | <img src="screenshots/03_cadastro.png" width="190"> | <img src="screenshots/04_categorias.png" width="190"> |

| Aba Resumo | Edição | Exclusão | Após recarregar |
|---|---|---|---|
| <img src="screenshots/05_resumo.png" width="190"> | <img src="screenshots/06_edicao.png" width="190"> | <img src="screenshots/07_exclusao.png" width="190"> | <img src="screenshots/08_recarregado.png" width="190"> |

- **Lista:** produtos em ordem alfabética, com ícone da categoria, preço e quantidade. Itens com menos de 5 unidades aparecem em vermelho. Tocar abre a edição; a lixeira ou o arraste para a esquerda pedem confirmação antes de excluir.
- **Validação:** com o formulário vazio, cada campo mostra sua mensagem e nada é enviado à API.
- **Categorias:** os produtos são agrupados por categoria, com a contagem de cada grupo.
- **Resumo:** total de produtos, unidades em estoque, valor total do estoque e lista dos itens com estoque baixo, tudo calculado pelo ViewModel.
- **Carregamento e erros:** durante as requisições aparece um indicador de progresso e o botão de salvar fica desabilitado. Se a API falhar, a tela mostra a mensagem e o botão "Tentar novamente".

### 4.2 Conceitos aplicados

| Conceito | Onde foi aplicado |
|---|---|
| Widgets e layout (`Scaffold`, `Card`, `ListTile`, `Column`, `SizedBox`) | Todas as telas em `lib/views/` |
| Ciclo de vida (`initState`, `dispose`) | `ProdutoFormPage`: cria e libera os `TextEditingController` |
| Navegação (`Navigator.push` / `pop`, dados pelo construtor e no retorno) | `abrirFormulario()` em `produto_form_page.dart` |
| Abas (`DefaultTabController`, `TabBar`, `TabBarView`) | `home_page.dart` |
| Listas (`ListView.builder`, `Dismissible`, `ExpansionTile`) | `produtos_tab.dart` e `categorias_tab.dart` |
| Formulário e validação (`Form`, `GlobalKey<FormState>`, `TextFormField`, `DropdownButtonFormField`) | `produto_form_page.dart` e `utils/validadores.dart` |
| Feedback (`SnackBar`, `AlertDialog`, `CircularProgressIndicator`) | Formulário, exclusão e `home_page.dart` |
| Estado com Provider (`ChangeNotifierProvider`, `context.watch`, `context.read`) | `main.dart` e todas as Views |
| MVVM (Model, Service, Repository, ViewModel, View) | Pastas `models`, `services`, `repositories`, `viewmodels` e `views` |
| Consumo de API (`http`, `async`/`await`, `jsonEncode`/`jsonDecode`, códigos de status) | `services/produto_service.dart` |
| Persistência local (`shared_preferences`) | `repositories/produto_repository.dart` |

### 4.3 Testes

`flutter analyze` não encontrou nenhum problema, e os 10 testes automatizados passaram:

| Arquivo | Teste | Resultado |
|---|---|---|
| `validadores_test.dart` | regras do nome | aprovado |
| `validadores_test.dart` | regras do preço | aprovado |
| `validadores_test.dart` | regras da quantidade e da categoria | aprovado |
| `validadores_test.dart` | formatação em reais | aprovado |
| `produto_viewmodel_test.dart` | sem produtos salvos, carregar não chama a API | aprovado |
| `produto_viewmodel_test.dart` | CRUD completo: cadastrar, listar, editar e excluir | aprovado |
| `produto_viewmodel_test.dart` | cálculos das abas Categorias e Resumo | aprovado |
| `produto_viewmodel_test.dart` | erro da API vira mensagem para a tela | aprovado |
| `widget_test.dart` | formulário vazio mostra os erros de validação | aprovado |
| `widget_test.dart` | cadastro válido volta para a lista com o produto | aprovado |

No teste ponta a ponta contra a API real, o aplicativo fez exatamente as requisições esperadas e todas responderam com sucesso:

| Ação | Requisição |
|---|---|
| Cadastro de 5 produtos | 5 × `POST /objects` |
| Edição do preço e da quantidade do "Fone Bluetooth" | `PUT /objects/{id}` |
| Exclusão da "Camiseta Básica" | `DELETE /objects/{id}` |
| Recarregar a página | `GET /objects?id=...` (voltaram os 4 produtos restantes) |

---

## 5 Discussão

A separação em camadas resolveu o problema descrito na introdução. As telas não fazem nenhuma requisição nem cálculo: só leem o estado do `ProdutoViewModel` e chamam seus métodos. Assim, a mesma lista alimenta três abas sem repetir código, e uma alteração feita no formulário aparece na hora em todas elas. A camada de dados também pôde ser trocada por uma API falsa nos testes sem mudar nenhuma tela.

Duas decisões foram tomadas por causa da API escolhida. Atualizar a lista com a resposta de cada POST, PUT e DELETE, em vez de recarregar tudo, economiza requisições e deixa o aplicativo mais rápido. Em troca, se outro aparelho alterar os mesmos produtos, a mudança só aparece ao tocar em "Atualizar". Guardar os ids no aparelho foi a forma de listar os produtos criados, já que a API não oferece essa listagem sem autenticação.

**Limitações:**

- Os produtos ficam ligados ao aparelho (ou ao navegador) que os cadastrou. Outro aparelho não os vê, porque não tem os ids.
- O limite gratuito da API é de 50 requisições por dia por usuário. Ao passar dele, o aplicativo mostra a mensagem de erro da API.
- Não há autenticação: quem souber o id de um produto pode alterá-lo diretamente na API.

**Trabalhos futuros:** usar uma API com autenticação e listagem por usuário, guardar uma cópia da lista para uso sem internet e adicionar busca e ordenação na lista.

---

## 6 Conclusão

O aplicativo atingiu o objetivo geral: realiza as quatro operações CRUD em uma API REST real, organizado em MVVM, com o estado compartilhado pelo Provider. Os objetivos específicos foram cumpridos e verificados por testes automatizados e por um teste no navegador contra a API. O trabalho mostrou, na prática, que separar a interface da lógica e dos dados deixa o código mais fácil de entender, de testar e de mudar, que era o problema levantado no início.

---

## Como executar

**Pré-requisitos:** Flutter 3.35 ou mais recente e um emulador Android, um celular conectado ou o Google Chrome. É preciso ter internet.

```bash
git clone https://github.com/dlr-1337/crud-produtos-mvvm.git
cd crud-produtos-mvvm
flutter pub get
flutter run
```

Para abrir no navegador, use `flutter run -d chrome`. Para rodar os testes automatizados, que não usam a internet:

```bash
flutter test
```

---

## Referências

DART. **Asynchronous programming: futures, async, await**. Disponível em: https://dart.dev/libraries/async/async-await. Acesso em: 8 dez. 2026.

FLUTTER. **Guide to app architecture**. Disponível em: https://docs.flutter.dev/app-architecture/guide. Acesso em: 8 dez. 2026.

FLUTTER. **Build a form with validation**. Disponível em: https://docs.flutter.dev/cookbook/forms/validation. Acesso em: 8 dez. 2026.

FLUTTER. **Fetch data from the internet**. Disponível em: https://docs.flutter.dev/cookbook/networking/fetch-data. Acesso em: 8 dez. 2026.

FLUTTER. **Simple app state management**. Disponível em: https://docs.flutter.dev/data-and-backend/state-mgmt/simple. Acesso em: 8 dez. 2026.

FLUTTER. **Work with tabs**. Disponível em: https://docs.flutter.dev/cookbook/design/tabs. Acesso em: 8 dez. 2026.

RESTFUL-API.DEV. **A real REST API for testing and prototyping**. Disponível em: https://restful-api.dev. Acesso em: 8 dez. 2026.
