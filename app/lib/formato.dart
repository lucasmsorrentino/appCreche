import 'package:intl/intl.dart';

final _dia = DateFormat("EEE, d 'de' MMM", 'pt_BR');
final _hora = DateFormat('HH:mm', 'pt_BR');

String dia(DateTime d) {
  final hoje = DateTime.now();
  final h = DateTime(hoje.year, hoje.month, hoje.day);
  final x = DateTime(d.year, d.month, d.day);
  if (x == h) return 'Hoje';
  if (x == h.subtract(const Duration(days: 1))) return 'Ontem';
  if (x == h.add(const Duration(days: 1))) return 'Amanhã';
  return _dia.format(d);
}

String diaHora(DateTime d) => '${dia(d)}, ${_hora.format(d)}';

String idade(DateTime nascimento) {
  final hoje = DateTime.now();
  var meses = (hoje.year - nascimento.year) * 12 + hoje.month - nascimento.month;
  if (hoje.day < nascimento.day) meses--;
  if (meses < 24) return '$meses ${meses == 1 ? 'mês' : 'meses'}';
  final anos = meses ~/ 12;
  return '$anos anos';
}
