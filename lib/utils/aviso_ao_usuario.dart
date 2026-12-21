/// Falha com uma mensagem pronta para a tela: [comAviso] a mostra no lugar
/// do aviso genérico da ação.
class AvisoAoUsuario implements Exception {
  final String mensagem;

  const AvisoAoUsuario(this.mensagem);

  @override
  String toString() => mensagem;
}
