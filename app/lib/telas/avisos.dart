import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/repositorio.dart';
import '../formato.dart';
import '../models.dart';
import '../sessao.dart';
import 'comum.dart';

class AvisosTela extends StatefulWidget {
  const AvisosTela({super.key});
  @override
  State<AvisosTela> createState() => _AvisosTelaState();
}

class _AvisosTelaState extends State<AvisosTela> {
  final _lista = GlobalKey<CarregadorState<Aviso>>();

  @override
  Widget build(BuildContext context) {
    final repo = context.read<Repositorio>();
    final equipe = context.watch<Sessao>().usuario!.equipe;
    return Scaffold(
      body: Carregador<Aviso>(
        key: _lista,
        buscar: repo.avisos,
        vazio: 'Nenhum aviso por enquanto.',
        iconeVazio: Icons.campaign_outlined,
        construir: (context, avisos, recarregar) => ListView.separated(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 96),
          itemCount: avisos.length,
          separatorBuilder: (_, _) => const SizedBox(height: 8),
          itemBuilder: (context, i) => _CartaoAviso(
            aviso: avisos[i],
            aoApagar: equipe
                ? () async {
                    try {
                      await repo.apagarAviso(avisos[i].id);
                      await recarregar();
                    } catch (e) {
                      if (context.mounted) mostrarErro(context, e);
                    }
                  }
                : null,
          ),
        ),
      ),
      floatingActionButton: equipe
          ? FloatingActionButton.extended(
              icon: const Icon(Icons.add),
              label: const Text('Novo aviso'),
              onPressed: () => _novo(context, repo),
            )
          : null,
    );
  }

  Future<void> _novo(BuildContext context, Repositorio repo) async {
    final titulo = TextEditingController();
    final conteudo = TextEditingController();
    String? turma;
    final turmas = (await repo.criancas()).map((c) => c.turma).toSet().toList()..sort();
    if (!context.mounted) return;
    final ok = await abrirFormulario(context, titulo: 'Novo aviso', campos: [
      TextFormField(controller: titulo, decoration: const InputDecoration(labelText: 'Título'), validator: obrigatorio),
      TextFormField(
          controller: conteudo,
          minLines: 3,
          maxLines: 6,
          decoration: const InputDecoration(labelText: 'Mensagem'),
          validator: obrigatorio),
      DropdownButtonFormField<String?>(
        decoration: const InputDecoration(labelText: 'Para quem'),
        items: [
          const DropdownMenuItem(value: null, child: Text('Todas as turmas')),
          for (final t in turmas) DropdownMenuItem(value: t, child: Text(t)),
        ],
        onChanged: (v) => turma = v,
      ),
    ], salvar: () => repo.publicarAviso(titulo.text.trim(), conteudo.text.trim(), turma));
    if (ok == true) _lista.currentState?.recarregar();
  }
}

class _CartaoAviso extends StatelessWidget {
  final Aviso aviso;
  final VoidCallback? aoApagar;
  const _CartaoAviso({required this.aviso, this.aoApagar});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: Text(aviso.titulo, style: t.titleMedium)),
            if (aoApagar != null)
              IconButton(tooltip: 'Apagar aviso', icon: const Icon(Icons.delete_outline), onPressed: aoApagar),
          ]),
          Padding(padding: const EdgeInsets.only(right: 8), child: Text(aviso.conteudo)),
          const SizedBox(height: 10),
          Wrap(spacing: 12, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
            Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.schedule, size: 16, color: cs.onSurfaceVariant),
              const SizedBox(width: 4),
              Text(diaHora(aviso.criadoEm), style: t.bodySmall),
            ]),
            Chip(
              label: Text(aviso.turma ?? 'Todas as turmas'),
              visualDensity: VisualDensity.compact,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          ]),
        ]),
      ),
    );
  }
}
