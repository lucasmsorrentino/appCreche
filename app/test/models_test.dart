import 'package:cmei_conecta/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Usuario lê o perfil e sabe se é equipe', () {
    final u = Usuario.fromJson({'id': 1, 'nome': 'Helena', 'email': 'h@x.org', 'perfil': 'educador'});
    expect(u.perfil, Perfil.educador);
    expect(u.equipe, isTrue);
    expect(perfilDe('qualquer'), Perfil.responsavel);
  });

  test('Rotina vai e volta em JSON com a data no formato da API', () {
    final r = Rotina(id: 0, criancaId: 7, dia: DateTime(2030, 3, 4), alimentacao: 'a', sono: 's', atividades: 'x');
    final j = r.toJson();
    expect(j['dia'], '2030-03-04');
    expect(j.containsKey('observacoes'), isFalse);
    final volta = Rotina.fromJson({...j, 'id': 9});
    expect(volta.dia, DateTime(2030, 3, 4));
  });

  test('Saude aceita temperatura inteira vinda da API', () {
    final s = Saude.fromJson({
      'id': 1, 'crianca_id': 2, 'momento': '2030-01-01T10:00:00', 'tipo': 'sintoma', 'descricao': 'febre', 'temperatura': 38
    });
    expect(s.temperatura, 38.0);
  });
}
