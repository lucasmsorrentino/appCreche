import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../config.dart';
import '../models.dart';
import '../sessao.dart';
import 'agenda.dart';
import 'avisos.dart';
import 'diario.dart';

class InicioTela extends StatefulWidget {
  const InicioTela({super.key});
  @override
  State<InicioTela> createState() => _InicioTelaState();
}

class _InicioTelaState extends State<InicioTela> {
  int _aba = 0;

  @override
  Widget build(BuildContext context) {
    final u = context.watch<Sessao>().usuario!;
    const titulos = ['Avisos', 'Diário', 'Agenda'];
    return Scaffold(
      appBar: AppBar(
        title: Text(titulos[_aba]),
        actions: [
          if (Config.demo)
            const Padding(padding: EdgeInsets.only(right: 4), child: Chip(label: Text('demo'), visualDensity: VisualDensity.compact)),
          IconButton(
            tooltip: 'Perfil',
            icon: CircleAvatar(radius: 16, child: Text(u.nome.characters.first)),
            onPressed: () => _perfil(context, u),
          ),
        ],
      ),
      body: IndexedStack(index: _aba, children: const [AvisosTela(), DiarioTela(), AgendaTela()]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _aba,
        onDestinationSelected: (i) => setState(() => _aba = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.campaign_outlined), selectedIcon: Icon(Icons.campaign), label: 'Avisos'),
          NavigationDestination(icon: Icon(Icons.menu_book_outlined), selectedIcon: Icon(Icons.menu_book), label: 'Diário'),
          NavigationDestination(icon: Icon(Icons.event_outlined), selectedIcon: Icon(Icons.event), label: 'Agenda'),
        ],
      ),
    );
  }

  void _perfil(BuildContext context, Usuario u) {
    const nomes = {Perfil.responsavel: 'Responsável', Perfil.educador: 'Educador(a)', Perfil.admin: 'Direção'};
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          ListTile(
            leading: CircleAvatar(child: Text(u.nome.characters.first)),
            title: Text(u.nome),
            subtitle: Text('${nomes[u.perfil]} · ${u.email}'),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            icon: const Icon(Icons.logout),
            label: const Text('Sair'),
            onPressed: () {
              Navigator.pop(ctx);
              context.read<Sessao>().sair();
            },
          ),
        ]),
      ),
    );
  }
}
