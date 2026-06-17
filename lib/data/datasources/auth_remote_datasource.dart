import '../../core/network/http_client.dart';
import '../models/user_session_model.dart';

/// Fonte de dados remota para autenticação usando a API DummyJSON.
class AuthRemoteDatasource {
  final HttpClient _httpClient;

  /// URL base da API DummyJSON.
  static const String _baseUrl = 'https://dummyjson.com';

  /// Cria um AuthRemoteDatasource com o HttpClient informado.
  AuthRemoteDatasource({required HttpClient httpClient})
    : _httpClient = httpClient;

  /// Realiza POST /auth/login com as credenciais informadas.
  /// Retorna um [UserSessionModel] em caso de sucesso.
  /// Lança [Failure] em credenciais inválidas ou erro de rede.
  Future<UserSessionModel> login({
    required String username,
    required String password,
  }) async {
    final response = await _httpClient.post(
      '$_baseUrl/auth/login',
      {'username': username, 'password': password, 'expiresInMins': 60},
    );

    if (response is Map<String, dynamic>) {
      return UserSessionModel.fromJson(response);
    } else {
      throw const FormatException('Invalid login response format');
    }
  }
}
