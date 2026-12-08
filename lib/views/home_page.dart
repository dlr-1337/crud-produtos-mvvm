import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../viewmodels/produto_viewmodel.dart';
import 'categorias_tab.dart';
import 'produto_form_page.dart';
import 'produtos_tab.dart';
import 'resumo_tab.dart';

// Tela principal com três abas (DefaultTabController + TabBar + TabBarView)
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    // watch: reconstrói a tela sempre que o ViewModel chamar notifyListeners()
    final viewModel = context.watch<ProdutoViewModel>();

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Catálogo de Produtos'),
          actions: [
            IconButton(
              tooltip: 'Atualizar',
              icon: const Icon(Icons.refresh),
              onPressed: viewModel.isLoading ? null : viewModel.carregar,
            ),
          ],
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.list_alt), text: 'Produtos'),
              Tab(icon: Icon(Icons.category), text: 'Categorias'),
              Tab(icon: Icon(Icons.bar_chart), text: 'Resumo'),
            ],
          ),
        ),
        body: _corpo(viewModel),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => abrirFormulario(context),
          icon: const Icon(Icons.add),
          label: const Text('Novo produto'),
        ),
      ),
    );
  }

  // Carregando -> erro -> abas com os dados
  Widget _corpo(ProdutoViewModel viewModel) {
    if (viewModel.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (viewModel.errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.cloud_off, size: 64),
              const SizedBox(height: 16),
              Text(viewModel.errorMessage!, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: viewModel.carregar,
                icon: const Icon(Icons.refresh),
                label: const Text('Tentar novamente'),
              ),
            ],
          ),
        ),
      );
    }
    return const TabBarView(
      children: [ProdutosTab(), CategoriasTab(), ResumoTab()],
    );
  }
}

// Mensagem das abas quando ainda não há produtos
class ListaVazia extends StatelessWidget {
  const ListaVazia({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Text(
          'Nenhum produto cadastrado.\nToque em "Novo produto" para começar.',
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
