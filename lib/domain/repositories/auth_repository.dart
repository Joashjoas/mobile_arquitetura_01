import '../entities/user_session.dart';

/// Interface abstrata do repositório para operações de autenticação.
/// Define o contrato para autenticar usuários junto à API.
abstract class AuthRepository {
  /// Autentica o usuário com [username] e [password].
  /// Retorna a [UserSession] do usuário autenticado.
  /// Lança [Failure] caso as credenciais sejam inválidas ou ocorra erro de rede.
  Future<UserSession> login({
    required String username,
    required String password,
  });
}
