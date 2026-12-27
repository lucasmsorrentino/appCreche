import '../models.dart';
import 'repositorio.dart';

/// Repositório em memória para demonstração, com as mesmas regras de acesso da API.
/// Os dados são fictícios e somem ao recarregar o app.
class DemoRepositorio implements Repositorio {
  static const senha = 'demo1234';
  static const contas = {
    'carla@exemplo.org': Usuario(id: 3, nome: 'Carla Souza', email: 'carla@exemplo.org', perfil: Perfil.responsavel),
    'helena@exemplo.org': Usuario(id: 2, nome: 'Prof. Helena', email: 'helena@exemplo.org', perfil: Perfil.educador),
    'direcao@exemplo.org': Usuario(id: 1, nome: 'Direção CMEI', email: 'direcao@exemplo.org', perfil: Perfil.admin),
  };

  final Duration atraso;
  Usuario? _eu;
  int _seq = 100;
  late final List<Crianca> _criancas;
  final Map<int, Set<int>> _filhos = {3: {1, 2}};
  late final List<Aviso> _avisos;
  late final List<Rotina> _rotinas;
  late final List<Saude> _saude;
  late final List<Evento> _eventos;

  DemoRepositorio({this.atraso = const Duration(milliseconds: 250)}) {
    final agora = DateTime.now();
    final hoje = DateTime(agora.year, agora.month, agora.day);
    _criancas = [
      Crianca(id: 1, nome: 'Ana Souza', nascimento: DateTime(hoje.year - 3, 5, 12), turma: 'Maternal II'),
      Crianca(id: 2, nome: 'Beto Souza', nascimento: DateTime(hoje.year - 1, 9, 3), turma: 'Berçário'),
      Crianca(id: 3, nome: 'Caio Lima', nascimento: DateTime(hoje.year - 3, 2, 20), turma: 'Maternal II'),
    ];
    _avisos = [
      Aviso(id: 1, titulo: 'Reunião de pais', conteudo: 'Quinta-feira às 18h, no pátio. Traga sugestões para a festa junina.', criadoEm: agora),
      Aviso(id: 2, titulo: 'Passeio ao parque', conteudo: 'Mandem boné e garrafinha de água na sexta.', turma: 'Maternal II', criadoEm: agora.subtract(const Duration(hours: 3))),
      Aviso(id: 3, titulo: 'Troca de fraldas', conteudo: 'Por favor, reponham o pacote de fraldas na mochila.', turma: 'Berçário', criadoEm: agora.subtract(const Duration(days: 1))),
    ];
    _rotinas = [
      Rotina(id: 1, criancaId: 1, dia: hoje, alimentacao: 'Comeu tudo no almoço; aceitou fruta no lanche.', sono: 'Dormiu 1h30 após o almoço.', atividades: 'Pintura com guache e roda de música.'),
      Rotina(id: 2, criancaId: 1, dia: hoje.subtract(const Duration(days: 1)), alimentacao: 'Comeu metade do almoço.', sono: 'Dormiu 1h.', atividades: 'Brincadeira no parquinho.', observacoes: 'Estava um pouco sonolenta pela manhã.'),
      Rotina(id: 3, criancaId: 2, dia: hoje, alimentacao: 'Mamadeira às 9h e papinha às 11h.', sono: 'Duas sonecas de 40 min.', atividades: 'Estimulação sensorial com tecidos.'),
    ];
    _saude = [
      Saude(id: 1, criancaId: 1, momento: agora.subtract(const Duration(hours: 2)), tipo: 'medicacao', descricao: 'Antitérmico conforme receita enviada pela família.', temperatura: 37.9),
      Saude(id: 2, criancaId: 2, momento: agora.subtract(const Duration(days: 2)), tipo: 'observacao', descricao: 'Pequena assadura; família avisada.'),
    ];
    _eventos = [
      Evento(id: 1, titulo: 'Reunião de pais', inicio: hoje.add(const Duration(days: 3)), tipo: 'reuniao'),
      Evento(id: 2, titulo: 'Festa junina', descricao: 'Apresentações das turmas a partir das 15h.', inicio: hoje.add(const Duration(days: 12))),
      Evento(id: 3, titulo: 'Feriado municipal', inicio: hoje.add(const Duration(days: 20)), tipo: 'feriado'),
    ];
  }

  Future<void> _espera() => Future.delayed(atraso);

  Usuario get _usuario => _eu ?? (throw ErroApi('Sessão expirada. Entre de novo.'));

  void _exigeEquipe() {
    if (!_usuario.equipe) throw ErroApi('Só a equipe do CMEI pode fazer isso');
  }

  List<Crianca> get _visiveis =>
      _usuario.equipe ? _criancas : _criancas.where((c) => (_filhos[_usuario.id] ?? {}).contains(c.id)).toList();

  void _exigeCrianca(int id) {
    if (!_visiveis.any((c) => c.id == id)) throw ErroApi('Criança não encontrada');
  }

  @override
  Future<Usuario> entrar(String email, String senha) async {
    await _espera();
    final u = contas[email.trim().toLowerCase()];
    if (u == null || senha != DemoRepositorio.senha) throw ErroApi('E-mail ou senha incorretos');
    return _eu = u;
  }

  @override
  Future<Usuario?> restaurar() async => _eu;

  @override
  Future<void> sair() async => _eu = null;

  @override
  Future<List<Aviso>> avisos() async {
    await _espera();
    final turmas = _visiveis.map((c) => c.turma).toSet();
    final l = _avisos.where((a) => _usuario.equipe || a.turma == null || turmas.contains(a.turma)).toList()
      ..sort((a, b) => b.criadoEm.compareTo(a.criadoEm));
    return l;
  }

  @override
  Future<Aviso> publicarAviso(String titulo, String conteudo, String? turma) async {
    await _espera();
    _exigeEquipe();
    final a = Aviso(id: ++_seq, titulo: titulo, conteudo: conteudo, turma: turma, criadoEm: DateTime.now());
    _avisos.add(a);
    return a;
  }

  @override
  Future<void> apagarAviso(int id) async {
    await _espera();
    _exigeEquipe();
    _avisos.removeWhere((a) => a.id == id);
  }

  @override
  Future<List<Crianca>> criancas() async {
    await _espera();
    return _visiveis;
  }

  @override
  Future<List<Rotina>> rotinas(int criancaId) async {
    await _espera();
    _exigeCrianca(criancaId);
    return _rotinas.where((r) => r.criancaId == criancaId).toList()..sort((a, b) => b.dia.compareTo(a.dia));
  }

  @override
  Future<Rotina> registrarRotina(Rotina r) async {
    await _espera();
    _exigeEquipe();
    _exigeCrianca(r.criancaId);
    final nova = Rotina(
        id: ++_seq,
        criancaId: r.criancaId,
        dia: r.dia,
        alimentacao: r.alimentacao,
        sono: r.sono,
        atividades: r.atividades,
        observacoes: r.observacoes);
    _rotinas.add(nova);
    return nova;
  }

  @override
  Future<List<Saude>> saude(int criancaId) async {
    await _espera();
    _exigeCrianca(criancaId);
    return _saude.where((s) => s.criancaId == criancaId).toList()..sort((a, b) => b.momento.compareTo(a.momento));
  }

  @override
  Future<Saude> registrarSaude(Saude s) async {
    await _espera();
    _exigeEquipe();
    _exigeCrianca(s.criancaId);
    if (s.temperatura != null && (s.temperatura! < 30 || s.temperatura! > 45)) {
      throw ErroApi('Temperatura fora do intervalo esperado');
    }
    final novo = Saude(
        id: ++_seq,
        criancaId: s.criancaId,
        momento: s.momento,
        tipo: s.tipo,
        descricao: s.descricao,
        temperatura: s.temperatura);
    _saude.add(novo);
    return novo;
  }

  @override
  Future<List<Evento>> eventos() async {
    await _espera();
    return [..._eventos]..sort((a, b) => a.inicio.compareTo(b.inicio));
  }

  @override
  Future<Evento> criarEvento(Evento e) async {
    await _espera();
    _exigeEquipe();
    final novo = Evento(id: ++_seq, titulo: e.titulo, descricao: e.descricao, inicio: e.inicio, tipo: e.tipo);
    _eventos.add(novo);
    return novo;
  }
}
