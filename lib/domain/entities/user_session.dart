/// Entidade imutável que representa a sessão de um usuário autenticado.
/// Mantém os dados retornados pela API após o login bem-sucedido.
class UserSession {
  /// Identificador único do usuário.
  final int id;

  /// Nome de usuário (login).
  final String username;

  /// Primeiro nome do usuário autenticado.
  final String firstName;

  /// Sobrenome do usuário autenticado.
  final String lastName;

  /// URL do avatar do usuário.
  final String image;

  /// Token de acesso (JWT) emitido pela API.
  final String accessToken;

  /// Cria uma UserSession imutável com as propriedades informadas.
  const UserSession({
    required this.id,
    required this.username,
    required this.firstName,
    required this.lastName,
    required this.image,
    required this.accessToken,
  });

  /// Nome completo formatado para exibição na interface.
  String get displayName {
    final full = '$firstName $lastName'.trim();
    return full.isNotEmpty ? full : username;
  }

  @override
  String toString() => 'UserSession(id: $id, username: $username)';
}
