import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/produto.dart';
import '../utils/formatadores.dart';
import '../viewmodels/produto_viewmodel.dart';

// Aba 3: números do estoque calculados pelo ViewModel
class ResumoTab extends StatelessWidget {
  const ResumoTab({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<ProdutoViewModel>();
    final corAlerta = Theme.of(context).colorScheme.error;

    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 88),
      children: [
        _Indicador(
          icone: Icons.inventory_2,
          titulo: 'Produtos cadastrados',
          valor: '${viewModel.produtos.length}',
        ),
        _Indicador(
          icone: Icons.numbers,
          titulo: 'Unidades em estoque',
          valor: '${viewModel.totalUnidades}',
        ),
        _Indicador(
          icone: Icons.payments,
          titulo: 'Valor total do estoque',
          valor: formatarReal(viewModel.valorTotal),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 24, 4, 8),
          child: Text(
            'Estoque baixo (menos de $estoqueMinimo unidades)',
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        if (viewModel.estoqueBaixo.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 4),
            child: Text('Nenhum produto com estoque baixo.'),
          )
        else
          for (final produto in viewModel.estoqueBaixo)
            ListTile(
              leading: Icon(Icons.warning_amber, color: corAlerta),
              title: Text(produto.nome),
              trailing: Text('${produto.quantidade} un.'),
            ),
      ],
    );
  }
}

class _Indicador extends StatelessWidget {
  const _Indicador({
    required this.icone,
    required this.titulo,
    required this.valor,
  });

  final IconData icone;
  final String titulo;
  final String valor;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Icon(icone, size: 32),
        title: Text(titulo),
        trailing: Text(
          valor,
          style: Theme.of(context).textTheme.titleLarge
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
