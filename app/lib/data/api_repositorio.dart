import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../models.dart';
import 'repositorio.dart';

class ApiRepositorio implements Repositorio {
  final String base;
  final http.Client _http;
  String? _token;

  ApiRepositorio(this.base, {http.Client? client}) : _http = client ?? http.Client();

  Map<String, String> get _cab => {
        'Content-Type': 'application/json',
        if (_token != null) 'Authorization': 'Bearer $_token',
      };

  Uri _u(String p) => Uri.parse('$base$p');

  dynamic _ler(http.Response r) {
    final corpo = r.body.isEmpty ? null : jsonDecode(utf8.decode(r.bodyBytes));
    if (r.statusCode >= 200 && r.statusCode < 300) return corpo;
    final detalhe = corpo is Map ? corpo['detail'] : null;
    if (r.statusCode == 401) throw ErroApi(detalhe is String ? detalhe : 'Sessão expirada. Entre de novo.');
    throw ErroApi(detalhe is String ? detalhe : 'Erro ${r.statusCode} no servidor');
  }

  Future<dynamic> _get(String p) async => _ler(await _http.get(_u(p), headers: _cab));
  Future<dynamic> _post(String p, Object corpo) async =>
      _ler(await _http.post(_u(p), headers: _cab, body: jsonEncode(corpo)));

  @override
  Future<Usuario> entrar(String email, String senha) async {
    final r = await _http.post(_u('/token'), body: {'username': email, 'password': senha});
    _token = (_ler(r) as Map)['access_token'];
    (await SharedPreferences.getInstance()).setString('token', _token!);
    return Usuario.fromJson(await _get('/eu'));
  }

  @override
  Future<Usuario?> restaurar() async {
    _token = (await SharedPreferences.getInstance()).getString('token');
    if (_token == null) return null;
    try {
      return Usuario.fromJson(await _get('/eu'));
    } catch (_) {
      await sair();
      return null;
    }
  }

  @override
  Future<void> sair() async {
    _token = null;
    (await SharedPreferences.getInstance()).remove('token');
  }

  List<T> _lista<T>(dynamic j, T Function(Map<String, dynamic>) f) =>
      (j as List).map((e) => f(e as Map<String, dynamic>)).toList();

  @override
  Future<List<Aviso>> avisos() async => _lista(await _get('/avisos'), Aviso.fromJson);

  @override
  Future<Aviso> publicarAviso(String titulo, String conteudo, String? turma) async =>
      Aviso.fromJson(await _post('/avisos', {'titulo': titulo, 'conteudo': conteudo, 'turma': turma}));

  @override
  Future<void> apagarAviso(int id) async => _ler(await _http.delete(_u('/avisos/$id'), headers: _cab));

  @override
  Future<List<Crianca>> criancas() async => _lista(await _get('/criancas'), Crianca.fromJson);

  @override
  Future<List<Rotina>> rotinas(int criancaId) async =>
      _lista(await _get('/criancas/$criancaId/rotinas'), Rotina.fromJson);

  @override
  Future<Rotina> registrarRotina(Rotina r) async =>
      Rotina.fromJson(await _post('/criancas/${r.criancaId}/rotinas', r.toJson()));

  @override
  Future<List<Saude>> saude(int criancaId) async => _lista(await _get('/criancas/$criancaId/saude'), Saude.fromJson);

  @override
  Future<Saude> registrarSaude(Saude s) async =>
      Saude.fromJson(await _post('/criancas/${s.criancaId}/saude', s.toJson()));

  @override
  Future<List<Evento>> eventos() async => _lista(await _get('/eventos'), Evento.fromJson);

  @override
  Future<Evento> criarEvento(Evento e) async => Evento.fromJson(await _post('/eventos', e.toJson()));
}
