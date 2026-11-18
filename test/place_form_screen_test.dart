import 'package:alo_visual/screens/place_form_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('formulário vazio mostra todos os erros de validação', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MaterialApp(home: PlaceFormScreen()));
    await tester.tap(find.text('Cadastrar local'));
    await tester.pump();

    expect(find.text('Preencha o nome.'), findsOneWidget);
    expect(find.text('Escolha uma categoria.'), findsOneWidget);
    expect(find.text('Preencha o endereço.'), findsOneWidget);
    expect(find.text('Preencha a cidade.'), findsOneWidget);
    expect(
      find.text('Marque pelo menos um recurso de acessibilidade.'),
      findsOneWidget,
    );
    expect(find.text('Preencha como funciona o atendimento.'), findsOneWidget);
  });

  testWidgets('texto curto demais também é recusado', (tester) async {
    tester.view.physicalSize = const Size(800, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MaterialApp(home: PlaceFormScreen()));
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Nome do estabelecimento'),
      'AB',
    );
    await tester.tap(find.text('Cadastrar local'));
    await tester.pump();

    expect(find.text('Escreva pelo menos 3 caracteres.'), findsOneWidget);
  });
}
