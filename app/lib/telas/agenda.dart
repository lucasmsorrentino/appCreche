import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../data/repositorio.dart';
import '../formato.dart';
import '../models.dart';
import '../sessao.dart';
import 'comum.dart';

const _tipos = {'evento': 'Evento', 'reuniao': 'Reunião', 'feriado': 'Feriado', 'cardapio': 'Cardápio'};

class AgendaTela extends StatefulWidget {
  const AgendaTela({super.key});
  @override
  State<AgendaTela> createState() => _AgendaTelaState();
}

class _AgendaTelaState extends State<AgendaTela> {
  final _lista = GlobalKey<CarregadorState<Evento>>();

  @override
  Widget build(BuildContext context) {
    final repo = context.read<Repositorio>();
    final equipe = context.watch<Sessao>().usuario!.equipe;
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      body: Carregador<Evento>(
        key: _lista,
        buscar: repo.eventos,
        vazio: 'Nada marcado na agenda.',
        iconeVazio: Icons.event_available,
        construir: (context, eventos, _) => ListView(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 96),
          children: [
            for (final e in eventos)
              Card(
                child: ListTile(
                  leading: Container(
                    width: 52,
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    decoration: BoxDecoration(
                        color: e.tipo == 'feriado' ? cs.tertiaryContainer : cs.primaryContainer,
                        borderRadius: BorderRadius.circular(10)),
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      Text('${e.inicio.day}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                      Text(DateFormat('MMM', 'pt_BR').format(e.inicio), style: const TextStyle(fontSize: 12)),
                    ]),
                  ),
                  title: Text(e.titulo),
                  subtitle: Text([_tipos[e.tipo] ?? e.tipo, dia(e.inicio), if (e.descricao.isNotEmpty) e.descricao].join(' · ')),
                ),
              ),
          ],
        ),
      ),
      floatingActionButton: equipe
          ? FloatingActionButton.extended(
              icon: const Icon(Icons.add),
              label: const Text('Novo evento'),
              onPressed: () => _novo(context, repo),
            )
          : null,
    );
  }

  Future<void> _novo(BuildContext context, Repositorio repo) async {
    final titulo = TextEditingController(), desc = TextEditingController();
    var tipo = 'evento';
    DateTime? data;
    final ok = await abrirFormulario(context, titulo: 'Novo evento', campos: [
      TextFormField(controller: titulo, decoration: const InputDecoration(labelText: 'Título'), validator: obrigatorio),
      TextFormField(controller: desc, decoration: const InputDecoration(labelText: 'Descrição (opcional)')),
      DropdownButtonFormField<String>(
        initialValue: tipo,
        decoration: const InputDecoration(labelText: 'Tipo'),
        items: [for (final t in _tipos.entries) DropdownMenuItem(value: t.key, child: Text(t.value))],
        onChanged: (v) => tipo = v ?? tipo,
      ),
      FormField<DateTime>(
        validator: (_) => data == null ? 'Escolha a data' : null,
        builder: (campo) => InputDecorator(
          decoration: InputDecoration(labelText: 'Data', errorText: campo.errorText),
          child: InkWell(
            onTap: () async {
              final hoje = DateTime.now();
              final d = await showDatePicker(
                  context: context, firstDate: hoje.subtract(const Duration(days: 30)), lastDate: hoje.add(const Duration(days: 365)), initialDate: hoje);
              if (d != null) {
                data = d;
                campo.didChange(d);
              }
            },
            child: Text(data == null ? 'Toque para escolher' : dia(data!)),
          ),
        ),
      ),
    ], salvar: () => repo.criarEvento(Evento(id: 0, titulo: titulo.text.trim(), descricao: desc.text.trim(), inicio: data!, tipo: tipo)));
    if (ok == true) _lista.currentState?.recarregar();
  }
}
