import 'package:flutter/foundation.dart';
import '../../domain/entities/user_session.dart';

/// Gerencia a sessão do usuário autenticado em memória.
///
/// Mantém a [UserSession] atual e notifica os ouvintes (via [ValueNotifier])
/// quando o usuário entra ou sai. É a fonte da verdade usada pelo `AuthGate`
/// para bloquear o acesso às telas internas enquanto não houver login.
class SessionManager {
  final ValueNotifier<UserSession?> _session = ValueNotifier(null);

  /// Notificador observável com a sessão atual (null quando deslogado).
  ValueNotifier<UserSession?> get session => _session;

  /// Sessão do usuário autenticado, ou null se não houver login ativo.
  UserSession? get current => _session.value;

  /// Indica se há um usuário autenticado no momento.
  bool get isAuthenticated => _session.value != null;

  /// Registra a sessão do usuário recém-autenticado.
  void start(UserSession userSession) {
    _session.value = userSession;
  }

  /// Encerra a sessão atual (logout).
  void clear() {
    _session.value = null;
  }

  /// Libera os recursos do notificador.
  void dispose() {
    _session.dispose();
  }
}
