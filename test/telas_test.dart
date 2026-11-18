import 'package:alo_visual/screens/place_form_screen.dart';
import 'package:alo_visual/theme/app_theme.dart';
import 'package:alo_visual/utils/links.dart';
import 'package:alo_visual/utils/validators.dart';
import 'package:alo_visual/widgets/libras_description.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Testa telas (sem banco), validações e links.
void main() {
  /// Abre um widget numa tela de notebook (1200 x 3000).
  Future<void> abrir(WidgetTester tester, Widget tela) async {
    tester.view.physicalSize = const Size(1200, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(),
        home: Scaffold(body: tela),
      ),
    );
  }

  testWidgets('formulário vazio mostra os erros', (tester) async {
    await abrir(tester, const PlaceFormScreen());
    await tester.tap(find.text('Cadastrar local'));
    await tester.pump();

    expect(find.text('Preencha o nome.'), findsOneWidget);
    expect(find.text('Escolha uma categoria.'), findsOneWidget);
    expect(find.text('Preencha a cidade.'), findsOneWidget);
    expect(find.text('Marque pelo menos um recurso.'), findsOneWidget);
    expect(find.text('Preencha como funciona o atendimento.'), findsOneWidget);
  });

  testWidgets(
    'sem internet/navegador, o avatar avisa; palavras-chave funcionam',
    (tester) async {
      await abrir(
        tester,
        const LibrasDescription(text: 'Envie uma mensagem no WhatsApp.'),
      );

      await tester.tap(find.text('Ver em Libras'));
      await tester.pumpAndSettle();
      expect(find.textContaining('precisa de internet'), findsOneWidget);

      await tester.tap(find.text('Palavras-chave'));
      await tester.pumpAndSettle();
      expect(find.text('WHATSAPP MENSAGEM ENVIAR'), findsOneWidget);
    },
  );

  test('validações de campos opcionais', () {
    expect(Validators.optionalPhone(''), isNull);
    expect(Validators.optionalPhone('(11) 91234-5678'), isNull);
    expect(Validators.optionalPhone('1234'), isNotNull);
    expect(Validators.optionalEmail('nao-e-email'), isNotNull);
  });

  test('telefone formatado', () {
    expect(Links.formatPhone('41992558206'), '(41) 99255-8206');
    expect(Links.formatPhone('08007262492'), '0800 726 2492');
  });
}
