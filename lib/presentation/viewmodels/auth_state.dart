/// Estado da tela de login.
class AuthState {
  /// Se uma requisição de login está em andamento.
  final bool isLoading;

  /// Mensagem de erro do login, ou null se não houver erro.
  final String? error;

  /// Cria um AuthState com as propriedades informadas.
  const AuthState({this.isLoading = false, this.error});

  /// Cria uma cópia deste estado com os campos informados substituídos.
  AuthState copyWith({bool? isLoading, String? error}) {
    return AuthState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}
