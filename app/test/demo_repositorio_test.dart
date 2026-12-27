import 'package:cmei_conecta/data/demo_repositorio.dart';
import 'package:cmei_conecta/data/repositorio.dart';
import 'package:cmei_conecta/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late DemoRepositorio repo;
  setUp(() => repo = DemoRepositorio(atraso: Duration.zero));

  test('senha errada é recusada', () async {
    expect(() => repo.entrar('carla@exemplo.org', 'x'), throwsA(isA<ErroApi>()));
  });

  test('responsável vê só os filhos e os avisos das turmas deles', () async {
    await repo.entrar('carla@exemplo.org', DemoRepositorio.senha);
    expect((await repo.criancas()).map((c) => c.nome), ['Ana Souza', 'Beto Souza']);
    expect(() => repo.rotinas(3), throwsA(isA<ErroApi>()));
    expect(() => repo.publicarAviso('t', 'c', null), throwsA(isA<ErroApi>()));
  });

  test('educadora registra rotina e o aviso de outra turma some para a família', () async {
    await repo.entrar('helena@exemplo.org', DemoRepositorio.senha);
    await repo.publicarAviso('Só Jardim', 'x', 'Jardim I');
    await repo.registrarRotina(Rotina(id: 0, criancaId: 1, dia: DateTime(2030, 1, 2), alimentacao: 'ok'));
    await repo.sair();
    await repo.entrar('carla@exemplo.org', DemoRepositorio.senha);
    expect((await repo.avisos()).any((a) => a.titulo == 'Só Jardim'), isFalse);
    expect((await repo.rotinas(1)).any((r) => r.dia == DateTime(2030, 1, 2)), isTrue);
  });
}
