import '../../core/errors/failure.dart';
import '../../domain/entities/user_session.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';

/// Implementação de [AuthRepository] que delega a autenticação
/// para a fonte de dados remota (DummyJSON).
class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDatasource _remoteDatasource;

  /// Cria um AuthRepositoryImpl com a fonte de dados informada.
  AuthRepositoryImpl({required AuthRemoteDatasource remoteDatasource})
    : _remoteDatasource = remoteDatasource;

  @override
  Future<UserSession> login({
    required String username,
    required String password,
  }) async {
    try {
      final model = await _remoteDatasource.login(
        username: username,
        password: password,
      );
      return model.toEntity();
    } on Failure {
      // Propaga falhas conhecidas (credenciais inválidas, rede) para a apresentação.
      rethrow;
    } catch (e) {
      throw Failure('Não foi possível realizar o login: ${e.toString()}');
    }
  }
}
