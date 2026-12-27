import 'package:material_ui/material_ui.dart';

import '../data/repositorio.dart';

/// Carrega uma lista e mostra carregando, erro (com tentar de novo), vazio ou o conteúdo.
class Carregador<T> extends StatefulWidget {
  final Future<List<T>> Function() buscar;
  final Widget Function(BuildContext, List<T>, Future<void> Function() recarregar) construir;
  final String vazio;
  final IconData iconeVazio;
  const Carregador(
      {super.key, required this.buscar, required this.construir, required this.vazio, this.iconeVazio = Icons.inbox});

  @override
  State<Carregador<T>> createState() => CarregadorState<T>();
}

class CarregadorState<T> extends State<Carregador<T>> {
  late Future<List<T>> _f = widget.buscar();

  Future<void> recarregar() async {
    final f = widget.buscar();
    setState(() {
      _f = f;
    });
    await f.catchError((_) => <T>[]);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<T>>(
      future: _f,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) return const Center(child: CircularProgressIndicator());
        if (snap.hasError) {
          return Mensagem(
              icone: Icons.cloud_off,
              texto: snap.error is ErroApi ? '${snap.error}' : 'Não foi possível falar com o servidor.',
              acao: TextButton(onPressed: recarregar, child: const Text('Tentar de novo')));
        }
        final itens = snap.data!;
        return RefreshIndicator(
          onRefresh: recarregar,
          child: itens.isEmpty
              ? ListView(children: [const SizedBox(height: 120), Mensagem(icone: widget.iconeVazio, texto: widget.vazio)])
              : widget.construir(context, itens, recarregar),
        );
      },
    );
  }
}

class Mensagem extends StatelessWidget {
  final IconData icone;
  final String texto;
  final Widget? acao;
  const Mensagem({super.key, required this.icone, required this.texto, this.acao});

  @override
  Widget build(BuildContext context) {
    final cor = Theme.of(context).colorScheme.onSurfaceVariant;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(icone, size: 48, color: cor),
          const SizedBox(height: 12),
          Text(texto, textAlign: TextAlign.center, style: TextStyle(color: cor)),
          ?acao,
        ]),
      ),
    );
  }
}

void mostrarErro(BuildContext context, Object e) {
  ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(e is ErroApi ? e.mensagem : 'Algo deu errado. Tente de novo.')));
}

/// Folha inferior com formulário e botão de salvar que mostra progresso.
Future<bool?> abrirFormulario(BuildContext context,
    {required String titulo, required List<Widget> campos, required Future<void> Function() salvar}) {
  final chave = GlobalKey<FormState>();
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (ctx) {
      var salvando = false;
      return StatefulBuilder(builder: (ctx, setS) {
        return Padding(
          padding: EdgeInsets.fromLTRB(20, 0, 20, MediaQuery.of(ctx).viewInsets.bottom + 20),
          child: Form(
            key: chave,
            child: SingleChildScrollView(
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Text(titulo, style: Theme.of(ctx).textTheme.titleLarge),
                const SizedBox(height: 16),
                for (final c in campos) Padding(padding: const EdgeInsets.only(bottom: 12), child: c),
                FilledButton(
                  onPressed: salvando
                      ? null
                      : () async {
                          if (!chave.currentState!.validate()) return;
                          setS(() => salvando = true);
                          try {
                            await salvar();
                            if (ctx.mounted) Navigator.pop(ctx, true);
                          } catch (e) {
                            setS(() => salvando = false);
                            if (ctx.mounted) mostrarErro(ctx, e);
                          }
                        },
                  child: Text(salvando ? 'Salvando…' : 'Salvar'),
                ),
              ]),
            ),
          ),
        );
      });
    },
  );
}

String? obrigatorio(String? v) => (v == null || v.trim().isEmpty) ? 'Preencha este campo' : null;
