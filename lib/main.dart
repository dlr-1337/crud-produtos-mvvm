import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'repositories/produto_repository.dart';
import 'services/produto_service.dart';
import 'viewmodels/produto_viewmodel.dart';
import 'views/home_page.dart';

void main() {
  runApp(
    // Coloca o ViewModel no topo da árvore: todas as telas podem usá-lo.
    // O "..carregar()" já busca os produtos assim que o app abre.
    ChangeNotifierProvider(
      create: (_) =>
          ProdutoViewModel(ProdutoRepository(ProdutoService()))..carregar(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Catálogo de Produtos',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.indigo),
      home: const HomePage(),
    );
  }
}
