import 'package:flutter/foundation.dart';

import 'data/repositorio.dart';
import 'models.dart';

class Sessao extends ChangeNotifier {
  final Repositorio repo;
  Usuario? usuario;
  bool carregando = true;

  Sessao(this.repo);

  Future<void> iniciar() async {
    usuario = await repo.restaurar();
    carregando = false;
    notifyListeners();
  }

  Future<void> entrar(String email, String senha) async {
    usuario = await repo.entrar(email, senha);
    notifyListeners();
  }

  Future<void> sair() async {
    await repo.sair();
    usuario = null;
    notifyListeners();
  }
}
