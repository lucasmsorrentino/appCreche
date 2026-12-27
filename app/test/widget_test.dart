import 'package:cmei_conecta/data/demo_repositorio.dart';
import 'package:cmei_conecta/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  setUpAll(() => initializeDateFormatting('pt_BR'));

  Future<void> abrir(WidgetTester t) async {
    t.view.physicalSize = const Size(1080, 2340);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    await t.pumpWidget(CmeiApp(repo: DemoRepositorio(atraso: Duration.zero)));
    await t.pumpAndSettle();
  }

  testWidgets('família entra pela demonstração e vê avisos, sem botão de publicar', (t) async {
    await abrir(t);
    await t.tap(find.text('Responsável'));
    await t.pumpAndSettle();
    expect(find.text('Reunião de pais'), findsOneWidget);
    expect(find.text('Novo aviso'), findsNothing);

    await t.tap(find.text('Diário').last);
    await t.pumpAndSettle();
    expect(find.text('Ana Souza'), findsOneWidget);
    expect(find.text('Caio Lima'), findsNothing);
  });

  testWidgets('educadora publica um aviso', (t) async {
    await abrir(t);
    await t.tap(find.text('Educadora'));
    await t.pumpAndSettle();
    await t.tap(find.text('Novo aviso'));
    await t.pumpAndSettle();
    await t.enterText(find.widgetWithText(TextFormField, 'Título'), 'Vacinação');
    await t.enterText(find.widgetWithText(TextFormField, 'Mensagem'), 'Tragam a carteirinha na segunda.');
    await t.tap(find.text('Salvar'));
    await t.pumpAndSettle();
    expect(find.text('Vacinação'), findsOneWidget);
  });

  testWidgets('login com senha errada mostra erro', (t) async {
    await abrir(t);
    await t.enterText(find.byKey(const Key('email')), 'carla@exemplo.org');
    await t.enterText(find.byKey(const Key('senha')), 'errada');
    await t.tap(find.byKey(const Key('entrar')));
    await t.pumpAndSettle();
    expect(find.text('E-mail ou senha incorretos'), findsOneWidget);
  });
}
