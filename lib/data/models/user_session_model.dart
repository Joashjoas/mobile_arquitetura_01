import '../../domain/entities/user_session.dart';

/// Modelo de dados para [UserSession] com desserialização JSON.
/// Estende a entidade de domínio com capacidades da camada de dados.
class UserSessionModel extends UserSession {
  /// Cria um UserSessionModel com as propriedades informadas.
  const UserSessionModel({
    required super.id,
    required super.username,
    required super.firstName,
    required super.lastName,
    required super.image,
    required super.accessToken,
  });

  /// Cria um [UserSessionModel] a partir do JSON retornado por POST /auth/login.
  factory UserSessionModel.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    if (id is! int) {
      throw const FormatException('Field "id" is required');
    }

    final username = json['username'];
    if (username is! String) {
      throw const FormatException('Field "username" is required');
    }

    // O DummyJSON usa "accessToken"; mantém compatibilidade com "token".
    final token = json['accessToken'] ?? json['token'];
    if (token is! String) {
      throw const FormatException('Field "accessToken" is required');
    }

    return UserSessionModel(
      id: id,
      username: username,
      firstName: json['firstName'] as String? ?? '',
      lastName: json['lastName'] as String? ?? '',
      image: json['image'] as String? ?? '',
      accessToken: token,
    );
  }

  /// Converte este modelo para a entidade de domínio [UserSession].
  UserSession toEntity() {
    return UserSession(
      id: id,
      username: username,
      firstName: firstName,
      lastName: lastName,
      image: image,
      accessToken: accessToken,
    );
  }
}
