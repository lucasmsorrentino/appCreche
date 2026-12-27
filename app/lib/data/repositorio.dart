import '../models.dart';

class ErroApi implements Exception {
  final String mensagem;
  ErroApi(this.mensagem);
  @override
  String toString() => mensagem;
}

/// Tudo o que o app pede à API. Há duas versões: a real (HTTP) e a de demonstração.
abstract class Repositorio {
  Future<Usuario> entrar(String email, String senha);
  Future<Usuario?> restaurar();
  Future<void> sair();

  Future<List<Aviso>> avisos();
  Future<Aviso> publicarAviso(String titulo, String conteudo, String? turma);
  Future<void> apagarAviso(int id);

  Future<List<Crianca>> criancas();
  Future<List<Rotina>> rotinas(int criancaId);
  Future<Rotina> registrarRotina(Rotina r);
  Future<List<Saude>> saude(int criancaId);
  Future<Saude> registrarSaude(Saude s);

  Future<List<Evento>> eventos();
  Future<Evento> criarEvento(Evento e);
}
