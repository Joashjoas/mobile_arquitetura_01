# mobile_arquitetura_01

Aplicativo Flutter com **login autenticado** e **catálogo de produtos**, demonstrando *Clean Architecture* com as camadas de dados, domínio e apresentação. Consome a API **DummyJSON** (https://dummyjson.com).

## Fluxo do aplicativo

1. **Tela de login** — valida usuário e senha e autentica via `POST /auth/login`.
2. **Sessão** — em caso de sucesso, a sessão do usuário é armazenada em memória (`SessionManager`). Sem sessão ativa, o acesso às telas internas fica bloqueado (`AuthGate`).
3. **Tela de produtos** — exibe o nome do usuário autenticado, a lista de produtos (`GET /products`) e um botão de logout.
4. **Detalhes do produto** — abre a tela de detalhes com nome, preço, descrição e imagem.
5. **Favoritos** — marca/desmarca produtos como favoritos, com atualização automática da interface.

### Credenciais de acesso

**Acesso rápido (conta demo local, offline):**

```
usuário: joao
senha:   123
```

**Autenticação real via DummyJSON (`POST /auth/login`):**

```
usuário: emilys
senha:   emilyspass
```

> A conta `joao/123` é apenas uma conveniência para avaliação rápida sem depender
> da rede. Qualquer outra credencial é autenticada de verdade pela API DummyJSON,
> preservando o requisito de uso do `POST /auth/login`.

## Arquitetura

Clean Architecture com separação explícita entre **modelo**, **serviço (datasource/repository)**, **sessão** e **tela**:

```
lib/
  core/
    errors/
      failure.dart                 # Exceção de domínio para falhas
    network/
      http_client.dart             # Wrapper HTTP (GET e POST) com tratamento de erro
    session/
      session_manager.dart         # Sessão do usuário autenticado (em memória)
    theme/
      app_theme.dart               # Identidade visual centralizada (Material 3)
  domain/
    entities/
      product.dart                 # Entidade Product (imutável)
      user_session.dart            # Entidade da sessão do usuário
    repositories/
      product_repository.dart      # Contrato do repositório de produtos
      auth_repository.dart         # Contrato do repositório de autenticação
  data/
    models/
      product_model.dart           # ProductModel (ajustado para DummyJSON: thumbnail/images)
      user_session_model.dart      # UserSessionModel (parse do /auth/login)
    datasources/
      product_remote_datasource.dart  # GET /products e GET /products/{id}
      product_cache_datasource.dart   # Cache em memória
      auth_remote_datasource.dart     # POST /auth/login
    repositories/
      product_repository_impl.dart    # Implementação do repositório de produtos
      auth_repository_impl.dart       # Implementação do repositório de autenticação
  presentation/
    viewmodels/
      product_state.dart           # Estado da listagem de produtos
      product_viewmodel.dart       # ViewModel de produtos e favoritos
      auth_state.dart              # Estado da tela de login
      auth_viewmodel.dart          # ViewModel de autenticação
    pages/
      login_page.dart              # Tela de login com validação
      product_page.dart            # Lista de produtos + usuário + logout
      product_detail_page.dart     # Detalhes do produto
    widgets/
      product_tile.dart            # Item de produto reutilizável
  main.dart                        # DI manual + AuthGate (bloqueio de acesso sem login)
```

## Identidade visual

A interface segue **Material 3** com um tema centralizado em `core/theme/app_theme.dart`,
evitando repetição de cores e estilos pelas telas. Destaques:

- Paleta base índigo (`seedColor`) com `ColorScheme.fromSeed`.
- Cards com cantos arredondados, borda sutil e imagens com fundo suave.
- Campos de texto preenchidos e botões com raio consistente.
- Preço exibido como *badge* na lista e na tela de detalhes.

## Gerência de estado adotada (justificativa)

O projeto usa **`ValueNotifier` + `ValueListenableBuilder`** (padrão MVVM), a forma nativa de *state management* reativo do Flutter — a mesma base sobre a qual o `Provider` é construído (`ChangeNotifierProvider` encapsula um `ChangeNotifier`).

Justificativa da escolha:

- **Reatividade automática:** ao alterar `state.value`, apenas os widgets inscritos via `ValueListenableBuilder` são reconstruídos (ex.: marcar um favorito atualiza a lista imediatamente).
- **Sem dependências externas:** mantém o app leve e 100% sobre a API do próprio Flutter.
- **Testável e desacoplado:** os `ViewModels` não conhecem a UI; recebem o repositório por injeção e expõem apenas o estado, o que permite testes de unidade (ver `test/`).

`setState` é usado pontualmente onde o estado é estritamente local ao widget (ex.: alternar a visibilidade da senha e validar o `Form` na `LoginPage`).

## Navegação

- **Login → Produtos:** controlado pelo `AuthGate` conforme a sessão (rota inicial).
- **Produtos → Detalhes:** `Navigator.push` com `MaterialPageRoute`.
- **Voltar:** botão padrão do `AppBar` (`Navigator.pop`); diálogos de logout também usam `Navigator.pop` para retornar o resultado.

## Como executar

```bash
flutter pub get
flutter run
```

Build de produção:

```bash
flutter build apk      # Android
flutter build web      # Web
```

## Tratamento de carregamento e erro

- **Login:** estado de carregamento no botão, validação local dos campos e exibição da mensagem de erro da API (ex.: "Invalid credentials") via `SnackBar`.
- **Produtos:** `CircularProgressIndicator` durante o carregamento, mensagem de erro com botão "Tentar novamente" e *fallback* para o cache em memória quando a rede falha.

## Checklist da atividade

- [x] Projeto Flutter executável
- [x] Organização em camadas (`core`, `domain`, `data`, `presentation`)
- [x] Uso da API DummyJSON
- [x] Tela de login com validação de usuário e senha
- [x] `POST /auth/login` funcionando e com tratamento de erro
- [x] Sessão de usuário autenticado (`SessionManager`)
- [x] Bloqueio de acesso sem login (`AuthGate`)
- [x] Tela principal de produtos com nome do usuário e botão de logout
- [x] `GET /products` com `ProductModel` ajustado para DummyJSON
- [x] Lista com título, preço e imagem
- [x] Tela de detalhes (nome, preço, descrição e imagem) com produto selecionado
- [x] Navegação com `Navigator.push` e `Navigator.pop`
- [x] Controle de favoritos (marcar/remover) com atualização automática da interface
- [x] Separação entre modelo, serviço, sessão e tela
- [x] Tratamento de carregamento e de erro nas requisições

## Questionário de Reflexão

1. **Em qual camada foi implementado o mecanismo de cache?**
   Na camada de dados (`lib/data/datasources/product_cache_datasource.dart`), usado pelo `ProductRepositoryImpl`. É adequado porque a camada de dados é responsável por IO/persistência, e o repositório decide a origem dos dados (remoto ou cache) sem acoplar domínio e apresentação às fontes concretas.

2. **Por que o ViewModel não deve realizar chamadas HTTP diretamente?**
   O ViewModel pertence à apresentação e deve apenas coordenar o estado da UI. Chamadas HTTP nele violariam a separação de responsabilidades, dificultariam testes e amarrariam a UI à infraestrutura de rede.

3. **O que poderia acontecer se a interface acessasse diretamente o DataSource?**
   A UI ficaria acoplada à implementação de dados, dificultando trocas futuras (API, cache, banco local) e espalhando a lógica de erro/fallback pela interface.

4. **Como essa arquitetura facilitaria a substituição da API por um banco local?**
   Como a UI depende do ViewModel e o domínio depende de interfaces de repositório, basta implementar outro DataSource (ex.: `LocalDatasource`) e ajustar o repositório. A camada de apresentação permanece inalterada.

## Versão

v2.1.0
