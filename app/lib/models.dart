enum Perfil { responsavel, educador, admin }

Perfil perfilDe(String s) => Perfil.values.firstWhere((p) => p.name == s, orElse: () => Perfil.responsavel);

DateTime _data(String s) => DateTime.parse(s);
String _dia(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

class Usuario {
  final int id;
  final String nome;
  final String email;
  final Perfil perfil;
  const Usuario({required this.id, required this.nome, required this.email, required this.perfil});

  bool get equipe => perfil != Perfil.responsavel;

  factory Usuario.fromJson(Map<String, dynamic> j) =>
      Usuario(id: j['id'], nome: j['nome'], email: j['email'], perfil: perfilDe(j['perfil']));
}

class Crianca {
  final int id;
  final String nome;
  final DateTime nascimento;
  final String turma;
  const Crianca({required this.id, required this.nome, required this.nascimento, required this.turma});

  factory Crianca.fromJson(Map<String, dynamic> j) =>
      Crianca(id: j['id'], nome: j['nome'], nascimento: _data(j['nascimento']), turma: j['turma']);

  String get primeiroNome => nome.split(' ').first;
}

class Aviso {
  final int id;
  final String titulo;
  final String conteudo;
  final String? turma;
  final DateTime criadoEm;
  const Aviso({required this.id, required this.titulo, required this.conteudo, this.turma, required this.criadoEm});

  factory Aviso.fromJson(Map<String, dynamic> j) => Aviso(
      id: j['id'], titulo: j['titulo'], conteudo: j['conteudo'], turma: j['turma'], criadoEm: _data(j['criado_em']));
}

class Rotina {
  final int id;
  final int criancaId;
  final DateTime dia;
  final String alimentacao;
  final String sono;
  final String atividades;
  final String? observacoes;
  const Rotina(
      {required this.id,
      required this.criancaId,
      required this.dia,
      this.alimentacao = '',
      this.sono = '',
      this.atividades = '',
      this.observacoes});

  factory Rotina.fromJson(Map<String, dynamic> j) => Rotina(
      id: j['id'],
      criancaId: j['crianca_id'],
      dia: _data(j['dia']),
      alimentacao: j['alimentacao'] ?? '',
      sono: j['sono'] ?? '',
      atividades: j['atividades'] ?? '',
      observacoes: j['observacoes']);

  Map<String, dynamic> toJson() => {
        'crianca_id': criancaId,
        'dia': _dia(dia),
        'alimentacao': alimentacao,
        'sono': sono,
        'atividades': atividades,
        if (observacoes != null && observacoes!.isNotEmpty) 'observacoes': observacoes,
      };
}

class Saude {
  final int id;
  final int criancaId;
  final DateTime momento;
  final String tipo; // medicacao | sintoma | observacao
  final String descricao;
  final double? temperatura;
  const Saude(
      {required this.id,
      required this.criancaId,
      required this.momento,
      required this.tipo,
      required this.descricao,
      this.temperatura});

  factory Saude.fromJson(Map<String, dynamic> j) => Saude(
      id: j['id'],
      criancaId: j['crianca_id'],
      momento: _data(j['momento']),
      tipo: j['tipo'],
      descricao: j['descricao'],
      temperatura: (j['temperatura'] as num?)?.toDouble());

  Map<String, dynamic> toJson() => {
        'crianca_id': criancaId,
        'momento': momento.toIso8601String(),
        'tipo': tipo,
        'descricao': descricao,
        if (temperatura != null) 'temperatura': temperatura,
      };
}

class Evento {
  final int id;
  final String titulo;
  final String descricao;
  final DateTime inicio;
  final String tipo; // evento | feriado | reuniao | cardapio
  const Evento({required this.id, required this.titulo, this.descricao = '', required this.inicio, this.tipo = 'evento'});

  factory Evento.fromJson(Map<String, dynamic> j) => Evento(
      id: j['id'], titulo: j['titulo'], descricao: j['descricao'] ?? '', inicio: _data(j['inicio']), tipo: j['tipo']);

  Map<String, dynamic> toJson() => {'titulo': titulo, 'descricao': descricao, 'inicio': _dia(inicio), 'tipo': tipo};
}
