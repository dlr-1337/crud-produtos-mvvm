import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/produto.dart';
import '../../utils/formatadores.dart';
import '../../viewmodels/produto_viewmodel.dart';
import '../produto_form_page.dart';

IconData iconeDaCategoria(String categoria) {
  return switch (categoria) {
    'Eletrônicos' => Icons.devices,
    'Alimentos' => Icons.restaurant,
    'Vestuário' => Icons.checkroom,
    'Livros' => Icons.menu_book,
    'Casa' => Icons.chair,
    _ => Icons.category,
  };
}

// Pergunta antes de excluir e mostra o resultado num SnackBar.
// Devolve true quando o produto foi excluído (usado pelo Dismissible).
Future<bool> confirmarExclusao(BuildContext context, Produto produto) async {
  // Pega antes dos awaits: depois da exclusão este card some da tela
  final viewModel = context.read<ProdutoViewModel>();
  final messenger = ScaffoldMessenger.of(context);

  final confirmou = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Excluir produto'),
      content: Text('Deseja excluir "${produto.nome}"?'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Excluir'),
        ),
      ],
    ),
  );
  if (confirmou != true) return false;

  final erro = await viewModel.remover(produto);
  messenger
    ..removeCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(erro ?? 'Produto excluído')));
  return erro == null;
}

// Item da lista: toque para editar, lixeira para excluir
class ProdutoCard extends StatelessWidget {
  const ProdutoCard({super.key, required this.produto});

  final Produto produto;

  @override
  Widget build(BuildContext context) {
    final corAlerta = Theme.of(context).colorScheme.error;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: ListTile(
        leading: CircleAvatar(child: Icon(iconeDaCategoria(produto.categoria))),
        title: Text(produto.nome, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Text(
          '${formatarReal(produto.preco)} • ${produto.quantidade} em estoque',
          style: produto.estoqueBaixo ? TextStyle(color: corAlerta) : null,
        ),
        trailing: IconButton(
          tooltip: 'Excluir',
          icon: const Icon(Icons.delete_outline),
          onPressed: () => confirmarExclusao(context, produto),
        ),
        onTap: () => abrirFormulario(context, produto: produto),
      ),
    );
  }
}
