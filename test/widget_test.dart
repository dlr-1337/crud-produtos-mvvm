import 'package:crud_produtos_mvvm/main.dart';
import 'package:crud_produtos_mvvm/repositories/produto_repository.dart';
import 'package:crud_produtos_mvvm/services/produto_service.dart';
import 'package:crud_produtos_mvvm/viewmodels/produto_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'api_falsa.dart';

void main() {
  late ApiFalsa api;

  Future<void> abrirApp(WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    api = ApiFalsa();
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => ProdutoViewModel(
          ProdutoRepository(ProdutoService(client: api.client)),
        )..carregar(),
        child: const MyApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('formulário vazio mostra os erros de validação', (tester) async {
    await abrirApp(tester);
    expect(
      find.text(
        'Nenhum produto cadastrado.\nToque em "Novo produto" para começar.',
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('Novo produto'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cadastrar'));
    await tester.pumpAndSettle();

    expect(find.text('Informe o nome do produto'), findsOneWidget);
    expect(find.text('Informe o preço'), findsOneWidget);
    expect(find.text('Informe a quantidade'), findsOneWidget);
    expect(find.text('Selecione uma categoria'), findsOneWidget);
    expect(api.chamadas, isEmpty); // nada foi enviado à API
  });

  testWidgets('cadastro válido volta para a lista com o produto', (
    tester,
  ) async {
    await abrirApp(tester);
    await tester.tap(find.text('Novo produto'));
    await tester.pumpAndSettle();

    final campos = find.byType(TextFormField);
    await tester.enterText(campos.at(0), 'Caderno');
    await tester.enterText(campos.at(1), '19,90');
    await tester.enterText(campos.at(2), '12');
    await tester.tap(find.text('Categoria'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Livros').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cadastrar'));
    await tester.pumpAndSettle();

    expect(find.text('Caderno'), findsOneWidget);
    expect(find.text('R\$ 19,90 • 12 em estoque'), findsOneWidget);
    expect(find.text('Produto cadastrado'), findsOneWidget); // SnackBar
    expect(api.chamadas.single, startsWith('POST'));
  });
}
