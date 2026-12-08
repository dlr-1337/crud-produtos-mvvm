import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../utils/formatadores.dart';
import '../viewmodels/produto_viewmodel.dart';
import 'home_page.dart';
import 'produto_form_page.dart';
import 'widgets/produto_card.dart';

// Aba 2: produtos agrupados por categoria
class CategoriasTab extends StatelessWidget {
  const CategoriasTab({super.key});

  @override
  Widget build(BuildContext context) {
    final grupos = context
        .watch<ProdutoViewModel>()
        .porCategoria
        .entries
        .toList();
    if (grupos.isEmpty) return const ListaVazia();

    return ListView.builder(
      padding: const EdgeInsets.only(top: 8, bottom: 88),
      itemCount: grupos.length,
      itemBuilder: (context, index) {
        final categoria = grupos[index].key;
        final produtos = grupos[index].value;
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: ExpansionTile(
            initiallyExpanded: true,
            shape: const Border(), // sem as linhas que o ExpansionTile desenha
            collapsedShape: const Border(),
            leading: Icon(iconeDaCategoria(categoria)),
            title: Text(categoria),
            subtitle: Text(
              produtos.length == 1
                  ? '1 produto'
                  : '${produtos.length} produtos',
            ),
            children: [
              for (final produto in produtos)
                ListTile(
                  title: Text(produto.nome),
                  trailing: Text(formatarReal(produto.preco)),
                  onTap: () => abrirFormulario(context, produto: produto),
                ),
            ],
          ),
        );
      },
    );
  }
}
