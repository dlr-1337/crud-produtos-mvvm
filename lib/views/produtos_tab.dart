import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../viewmodels/produto_viewmodel.dart';
import 'home_page.dart';
import 'widgets/produto_card.dart';

// Aba 1: todos os produtos. Arrastar para a esquerda também exclui.
class ProdutosTab extends StatelessWidget {
  const ProdutosTab({super.key});

  @override
  Widget build(BuildContext context) {
    final produtos = context.watch<ProdutoViewModel>().produtos;
    if (produtos.isEmpty) return const ListaVazia();

    return ListView.builder(
      padding: const EdgeInsets.only(top: 8, bottom: 88), // espaço do botão
      itemCount: produtos.length,
      itemBuilder: (context, index) {
        final produto = produtos[index];
        return Dismissible(
          key: ValueKey(produto.id),
          direction: DismissDirection.endToStart,
          background: Container(
            color: Colors.red,
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 24),
            child: const Icon(Icons.delete, color: Colors.white),
          ),
          confirmDismiss: (_) => confirmarExclusao(context, produto),
          child: ProdutoCard(produto: produto),
        );
      },
    );
  }
}
