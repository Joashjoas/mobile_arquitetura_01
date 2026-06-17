import 'package:flutter/foundation.dart';
import '../../core/errors/failure.dart';
import '../../core/session/session_manager.dart';
import '../../domain/entities/user_session.dart';
import '../../domain/repositories/auth_repository.dart';
import 'auth_state.dart';

/// ViewModel da tela de login.
///
/// Coordena a validação, a chamada de autenticação ao repositório e o
/// registro da sessão no [SessionManager]. Expõe o estado via [ValueNotifier]
/// para que a interface reaja a carregamento e erros automaticamente.
class AuthViewModel {
  final AuthRepository _repository;
  final SessionManager _sessionManager;

  final ValueNotifier<AuthState> _state = ValueNotifier(const AuthState());

  /// Estado observável da tela de login.
  ValueNotifier<AuthState> get state => _state;

  /// Cria um AuthViewModel com o repositório e o gerenciador de sessão.
  AuthViewModel({
    required AuthRepository repository,
    required SessionManager sessionManager,
  }) : _repository = repository,
       _sessionManager = sessionManager;

  /// Tenta autenticar com [username] e [password].
  ///
  /// Atualiza o estado para carregando e, em caso de sucesso, registra a
  /// sessão no [SessionManager] (o que dispara a navegação pelo `AuthGate`).
  /// Retorna `true` se o login foi bem-sucedido.
  Future<bool> login(String username, String password) async {
    _state.value = const AuthState(isLoading: true);

    // Conta de demonstração local (offline), útil para avaliação rápida sem
    // depender da rede. As demais credenciais continuam autenticando de
    // verdade via POST /auth/login do DummyJSON.
    if (username.trim().toLowerCase() == 'joao' && password == '123') {
      _sessionManager.start(_demoSession);
      _state.value = const AuthState(isLoading: false);
      return true;
    }

    try {
      final session = await _repository.login(
        username: username.trim(),
        password: password,
      );
      _sessionManager.start(session);
      _state.value = const AuthState(isLoading: false);
      return true;
    } on Failure catch (e) {
      _state.value = AuthState(isLoading: false, error: e.message);
      return false;
    } catch (e) {
      _state.value = const AuthState(
        isLoading: false,
        error: 'Não foi possível realizar o login. Tente novamente.',
      );
      return false;
    }
  }

  /// Sessão da conta de demonstração local (`joao` / `123`).
  static const UserSession _demoSession = UserSession(
    id: 0,
    username: 'joao',
    firstName: 'João',
    lastName: '',
    image: '',
    accessToken: 'demo-local-token',
  );

  /// Limpa a mensagem de erro atual (ao editar os campos, por exemplo).
  void clearError() {
    if (_state.value.error != null) {
      _state.value = _state.value.copyWith(error: null);
    }
  }

  /// Libera os recursos do ViewModel.
  void dispose() {
    _state.dispose();
  }
}
