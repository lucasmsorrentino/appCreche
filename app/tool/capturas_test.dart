// Gera as capturas de tela do README com fontes reais.
// Rode com: flutter test tool/capturas_test.dart --dart-define=FONTES=/caminho/para/material_fonts
import 'dart:io';
import 'dart:ui' as ui;

import 'package:cmei_conecta/data/demo_repositorio.dart';
import 'package:cmei_conecta/main.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

const fontes = String.fromEnvironment('FONTES');

Future<void> carregar(String familia, List<String> arquivos) async {
  final l = FontLoader(familia);
  for (final a in arquivos) {
    l.addFont(Future.value(ByteData.view(File('$fontes/$a').readAsBytesSync().buffer)));
  }
  await l.load();
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('pt_BR');
    await carregar('Roboto', ['Roboto-Regular.ttf', 'Roboto-Medium.ttf', 'Roboto-Bold.ttf']);
    await carregar('MaterialIcons', ['MaterialIcons-Regular.otf']);
  });

  Future<void> salvar(WidgetTester t, String nome) async {
    final ro = t.binding.rootElement!.renderObject!;
    final layer = ro.debugLayer! as OffsetLayer;
    final img = await t.runAsync(() => layer.toImage(Offset.zero & t.view.physicalSize, pixelRatio: 2 / t.view.devicePixelRatio));
    final bytes = await t.runAsync(() => img!.toByteData(format: ui.ImageByteFormat.png));
    Directory('../docs/capturas').createSync(recursive: true);
    File('../docs/capturas/$nome.png').writeAsBytesSync(bytes!.buffer.asUint8List());
  }

  testWidgets('capturas', (t) async {
    t.view.physicalSize = const Size(1170, 2532);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    await t.pumpWidget(CmeiApp(repo: DemoRepositorio(atraso: Duration.zero)));
    await t.pumpAndSettle();
    await salvar(t, '1-login');
    await t.tap(find.text('Responsável'));
    await t.pumpAndSettle();
    await salvar(t, '2-avisos');
    await t.tap(find.text('Diário').last);
    await t.pumpAndSettle();
    await t.tap(find.text('Ana Souza'));
    await t.pumpAndSettle();
    await salvar(t, '3-rotina');
    await t.tap(find.text('Saúde'));
    await t.pumpAndSettle();
    await salvar(t, '4-saude');
    await t.pageBack();
    await t.pumpAndSettle();
    await t.tap(find.text('Agenda').last);
    await t.pumpAndSettle();
    await salvar(t, '5-agenda');
  });
}
