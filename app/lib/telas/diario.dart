import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/repositorio.dart';
import '../formato.dart';
import '../models.dart';
import '../sessao.dart';
import 'comum.dart';

class DiarioTela extends StatelessWidget {
  const DiarioTela({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = context.read<Repositorio>();
    final equipe = context.watch<Sessao>().usuario!.equipe;
    return Carregador<Crianca>(
      buscar: repo.criancas,
      vazio: equipe ? 'Nenhuma criança cadastrada.' : 'Nenhuma criança ligada à sua conta. Fale com a direção do CMEI.',
      iconeVazio: Icons.child_care,
      construir: (context, criancas, _) => ListView(
        padding: const EdgeInsets.all(12),
        children: [
          for (final c in criancas)
            Card(
              child: ListTile(
                leading: CircleAvatar(child: Text(c.nome.characters.first)),
                title: Text(c.nome),
                subtitle: Text('${c.turma} · ${idade(c.nascimento)}'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => CriancaTela(crianca: c))),
              ),
            ),
        ],
      ),
    );
  }
}

class CriancaTela extends StatefulWidget {
  final Crianca crianca;
  const CriancaTela({super.key, required this.crianca});
  @override
  State<CriancaTela> createState() => _CriancaTelaState();
}

class _CriancaTelaState extends State<CriancaTela> with SingleTickerProviderStateMixin {
  late final _abas = TabController(length: 2, vsync: this)..addListener(() => setState(() {}));
  final _rotinas = GlobalKey<CarregadorState<Rotina>>();
  final _saude = GlobalKey<CarregadorState<Saude>>();

  @override
  Widget build(BuildContext context) {
    final repo = context.read<Repositorio>();
    final equipe = context.watch<Sessao>().usuario!.equipe;
    final c = widget.crianca;
    return Scaffold(
      appBar: AppBar(
        title: Text(c.nome),
        bottom: TabBar(controller: _abas, tabs: const [Tab(text: 'Rotina'), Tab(text: 'Saúde')]),
      ),
      body: TabBarView(controller: _abas, children: [
        Carregador<Rotina>(
          key: _rotinas,
          buscar: () => repo.rotinas(c.id),
          vazio: 'Ainda não há registro de rotina.',
          iconeVazio: Icons.menu_book_outlined,
          construir: (context, l, _) => ListView(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 96), children: [for (final r in l) _CartaoRotina(r)]),
        ),
        Carregador<Saude>(
          key: _saude,
          buscar: () => repo.saude(c.id),
          vazio: 'Nenhum registro de saúde.',
          iconeVazio: Icons.favorite_border,
          construir: (context, l, _) => ListView(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 96), children: [for (final s in l) _CartaoSaude(s)]),
        ),
      ]),
      floatingActionButton: equipe
          ? FloatingActionButton.extended(
              icon: const Icon(Icons.add),
              label: Text(_abas.index == 0 ? 'Registrar rotina' : 'Registrar saúde'),
              onPressed: () => _abas.index == 0 ? _novaRotina(context, repo) : _novaSaude(context, repo),
            )
          : null,
    );
  }

  Future<void> _novaRotina(BuildContext context, Repositorio repo) async {
    final alim = TextEditingController(), sono = TextEditingController();
    final ativ = TextEditingController(), obs = TextEditingController();
    final ok = await abrirFormulario(context, titulo: 'Rotina de hoje · ${widget.crianca.primeiroNome}', campos: [
      TextFormField(controller: alim, decoration: const InputDecoration(labelText: 'Alimentação'), validator: obrigatorio),
      TextFormField(controller: sono, decoration: const InputDecoration(labelText: 'Sono'), validator: obrigatorio),
      TextFormField(controller: ativ, decoration: const InputDecoration(labelText: 'Atividades'), validator: obrigatorio),
      TextFormField(controller: obs, decoration: const InputDecoration(labelText: 'Observações (opcional)')),
    ], salvar: () {
      final h = DateTime.now();
      return repo.registrarRotina(Rotina(
          id: 0,
          criancaId: widget.crianca.id,
          dia: DateTime(h.year, h.month, h.day),
          alimentacao: alim.text.trim(),
          sono: sono.text.trim(),
          atividades: ativ.text.trim(),
          observacoes: obs.text.trim()));
    });
    if (ok == true) _rotinas.currentState?.recarregar();
  }

  Future<void> _novaSaude(BuildContext context, Repositorio repo) async {
    final desc = TextEditingController(), temp = TextEditingController();
    var tipo = 'observacao';
    final ok = await abrirFormulario(context, titulo: 'Registro de saúde · ${widget.crianca.primeiroNome}', campos: [
      DropdownButtonFormField<String>(
        initialValue: tipo,
        decoration: const InputDecoration(labelText: 'Tipo'),
        items: const [
          DropdownMenuItem(value: 'observacao', child: Text('Observação')),
          DropdownMenuItem(value: 'sintoma', child: Text('Sintoma')),
          DropdownMenuItem(value: 'medicacao', child: Text('Medicação')),
        ],
        onChanged: (v) => tipo = v ?? tipo,
      ),
      TextFormField(controller: desc, minLines: 2, maxLines: 4, decoration: const InputDecoration(labelText: 'Descrição'), validator: obrigatorio),
      TextFormField(
        controller: temp,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: const InputDecoration(labelText: 'Temperatura em °C (opcional)'),
        validator: (v) {
          if (v == null || v.trim().isEmpty) return null;
          final t = double.tryParse(v.replaceAll(',', '.'));
          return (t == null || t < 30 || t > 45) ? 'Informe um valor entre 30 e 45' : null;
        },
      ),
    ], salvar: () {
      final t = double.tryParse(temp.text.replaceAll(',', '.'));
      return repo.registrarSaude(Saude(
          id: 0, criancaId: widget.crianca.id, momento: DateTime.now(), tipo: tipo, descricao: desc.text.trim(), temperatura: t));
    });
    if (ok == true) _saude.currentState?.recarregar();
  }
}

class _CartaoRotina extends StatelessWidget {
  final Rotina r;
  const _CartaoRotina(this.r);

  @override
  Widget build(BuildContext context) {
    Widget linha(IconData i, String rotulo, String texto) => Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(i, size: 20, color: Theme.of(context).colorScheme.primary),
            const SizedBox(width: 10),
            Expanded(child: Text.rich(TextSpan(children: [
              TextSpan(text: '$rotulo: ', style: const TextStyle(fontWeight: FontWeight.w600)),
              TextSpan(text: texto),
            ]))),
          ]),
        );
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(dia(r.dia), style: Theme.of(context).textTheme.titleMedium),
          if (r.alimentacao.isNotEmpty) linha(Icons.restaurant, 'Alimentação', r.alimentacao),
          if (r.sono.isNotEmpty) linha(Icons.bedtime_outlined, 'Sono', r.sono),
          if (r.atividades.isNotEmpty) linha(Icons.palette_outlined, 'Atividades', r.atividades),
          if ((r.observacoes ?? '').isNotEmpty) linha(Icons.sticky_note_2_outlined, 'Observações', r.observacoes!),
        ]),
      ),
    );
  }
}

class _CartaoSaude extends StatelessWidget {
  final Saude s;
  const _CartaoSaude(this.s);

  @override
  Widget build(BuildContext context) {
    const icones = {'medicacao': Icons.medication_outlined, 'sintoma': Icons.thermostat, 'observacao': Icons.visibility_outlined};
    const nomes = {'medicacao': 'Medicação', 'sintoma': 'Sintoma', 'observacao': 'Observação'};
    return Card(
      child: ListTile(
        leading: Icon(icones[s.tipo] ?? Icons.favorite_border, color: Theme.of(context).colorScheme.primary),
        title: Text(s.descricao),
        subtitle: Text([
          nomes[s.tipo] ?? s.tipo,
          diaHora(s.momento),
          if (s.temperatura != null) '${s.temperatura!.toStringAsFixed(1).replaceAll('.', ',')} °C',
        ].join(' · ')),
      ),
    );
  }
}
