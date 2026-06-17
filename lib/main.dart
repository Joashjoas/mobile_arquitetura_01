import 'package:flutter/material.dart';

import 'core/network/http_client.dart';
import 'core/session/session_manager.dart';
import 'core/theme/app_theme.dart';
import 'data/datasources/auth_remote_datasource.dart';
import 'data/datasources/product_remote_datasource.dart';
import 'data/datasources/product_cache_datasource.dart';
import 'data/repositories/auth_repository_impl.dart';
import 'data/repositories/product_repository_impl.dart';
import 'presentation/viewmodels/auth_viewmodel.dart';
import 'presentation/viewmodels/product_viewmodel.dart';
import 'presentation/pages/login_page.dart';
import 'presentation/pages/product_page.dart';

void main() {
  runApp(const MyApp());
}

/// Widget principal da aplicação que configura a injeção de dependência (DI manual).
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // 1. Infraestrutura compartilhada
    final httpClient = HttpClient();
    final sessionManager = SessionManager();

    // 2. Fluxo de autenticação
    final authRepository = AuthRepositoryImpl(
      remoteDatasource: AuthRemoteDatasource(httpClient: httpClient),
    );
    final authViewModel = AuthViewModel(
      repository: authRepository,
      sessionManager: sessionManager,
    );

    // 3. Fluxo de produtos
    final productRepository = ProductRepositoryImpl(
      remoteDatasource: ProductRemoteDatasource(httpClient: httpClient),
      cacheDatasource: ProductCacheDatasource(),
    );
    final productViewModel = ProductViewModel(repository: productRepository);

    return MaterialApp(
      title: 'Catálogo de Produtos',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      // O AuthGate decide qual tela exibir conforme a sessão (rota inicial).
      home: AuthGate(
        sessionManager: sessionManager,
        authViewModel: authViewModel,
        productViewModel: productViewModel,
      ),
    );
  }
}

/// Porteiro de autenticação: bloqueia o acesso às telas internas enquanto
/// não houver uma sessão ativa.
///
/// Observa o [SessionManager] e exibe a [LoginPage] quando não há usuário
/// autenticado ou a [ProductPage] quando há. Ao iniciar uma nova sessão,
/// dispara o carregamento dos produtos.
class AuthGate extends StatefulWidget {
  final SessionManager sessionManager;
  final AuthViewModel authViewModel;
  final ProductViewModel productViewModel;

  const AuthGate({
    super.key,
    required this.sessionManager,
    required this.authViewModel,
    required this.productViewModel,
  });

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  bool _productsLoadedForSession = false;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: widget.sessionManager.session,
      builder: (context, session, child) {
        // Sem sessão: mantém o acesso bloqueado exibindo o login.
        if (session == null) {
          _productsLoadedForSession = false;
          return LoginPage(viewModel: widget.authViewModel);
        }

        // Com sessão: carrega os produtos uma vez por sessão.
        if (!_productsLoadedForSession) {
          _productsLoadedForSession = true;
          widget.productViewModel.loadProducts();
        }

        return ProductPage(
          viewModel: widget.productViewModel,
          sessionManager: widget.sessionManager,
        );
      },
    );
  }
}
