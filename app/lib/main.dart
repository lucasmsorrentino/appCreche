import 'package:material_ui/material_ui.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

import 'config.dart';
import 'data/api_repositorio.dart';
import 'data/demo_repositorio.dart';
import 'data/repositorio.dart';
import 'sessao.dart';
import 'telas/inicio.dart';
import 'telas/login.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('pt_BR');
  final Repositorio repo = Config.demo ? DemoRepositorio() : ApiRepositorio(Config.apiUrl);
  runApp(CmeiApp(repo: repo));
}

class CmeiApp extends StatelessWidget {
  final Repositorio repo;
  const CmeiApp({super.key, required this.repo});

  @override
  Widget build(BuildContext context) {
    const semente = Color(0xFFE8743B);
    ThemeData tema(Brightness b) => ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: semente, brightness: b),
          useMaterial3: true,
          inputDecorationTheme: const InputDecorationTheme(border: OutlineInputBorder()),
        );
    return MultiProvider(
      providers: [
        Provider<Repositorio>.value(value: repo),
        ChangeNotifierProvider(create: (_) => Sessao(repo)..iniciar()),
      ],
      child: MaterialApp(
        title: 'CMEI Conecta',
        debugShowCheckedModeBanner: false,
        theme: tema(Brightness.light),
        darkTheme: tema(Brightness.dark),
        home: Consumer<Sessao>(builder: (context, s, _) {
          if (s.carregando) return const Scaffold(body: Center(child: CircularProgressIndicator()));
          return s.usuario == null ? const LoginTela() : const InicioTela();
        }),
      ),
    );
  }
}
