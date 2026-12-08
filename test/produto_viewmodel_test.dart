import 'package:crud_produtos_mvvm/models/produto.dart';
import 'package:crud_produtos_mvvm/repositories/produto_repository.dart';
import 'package:crud_produtos_mvvm/services/produto_service.dart';
import 'package:crud_produtos_mvvm/viewmodels/produto_viewmodel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'api_falsa.dart';

void main() {
  late ApiFalsa api;
  late ProdutoViewModel viewModel;

  ProdutoViewModel novoViewModel() =>
      ProdutoViewModel(ProdutoRepository(ProdutoService(client: api.client)));

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    api = ApiFalsa();
    viewModel = novoViewModel();
  });

  const notebook = Produto(
    nome: 'Notebook',
    preco: 3500,
    quantidade: 3,
    categoria: 'Eletrônicos',
  );
  const arroz = Produto(
    nome: 'Arroz 5 kg',
    preco: 27.9,
    quantidade: 40,
    categoria: 'Alimentos',
  );

  test('sem produtos salvos, carregar não chama a API', () async {
    await viewModel.carregar();
    expect(viewModel.produtos, isEmpty);
    expect(viewModel.errorMessage, isNull);
    expect(api.chamadas, isEmpty);
  });

  test('CRUD completo: cadastrar, listar, editar e excluir', () async {
    // Create
    expect(await viewModel.salvar(notebook), isNull);
    expect(await viewModel.salvar(arroz), isNull);
    expect(viewModel.produtos.map((p) => p.nome), ['Arroz 5 kg', 'Notebook']);

    // Read: outro ViewModel (app reaberto) acha os produtos pelos ids salvos
    final reaberto = novoViewModel();
    await reaberto.carregar();
    expect(reaberto.produtos.map((p) => p.nome), ['Arroz 5 kg', 'Notebook']);
    expect(reaberto.produtos.first.categoria, 'Alimentos');

    // Update
    final editado = Produto(
      id: viewModel.produtos.last.id,
      nome: 'Notebook Gamer',
      preco: 5200.5,
      quantidade: 2,
      categoria: 'Eletrônicos',
    );
    expect(await viewModel.salvar(editado), isNull);
    expect(viewModel.produtos.last.nome, 'Notebook Gamer');
    expect(viewModel.produtos.last.preco, 5200.5);
    expect(api.chamadas.last, startsWith('PUT'));

    // Delete
    expect(await viewModel.remover(viewModel.produtos.first), isNull);
    expect(viewModel.produtos.map((p) => p.nome), ['Notebook Gamer']);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getStringList('ids_produtos'), [viewModel.produtos.first.id]);
  });

  test('cálculos das abas Categorias e Resumo', () async {
    await viewModel.salvar(notebook);
    await viewModel.salvar(arroz);

    expect(viewModel.porCategoria.keys, ['Eletrônicos', 'Alimentos']);
    expect(viewModel.totalUnidades, 43);
    expect(viewModel.valorTotal, closeTo(3500 * 3 + 27.9 * 40, 0.001));
    expect(viewModel.estoqueBaixo.map((p) => p.nome), ['Notebook']);
    expect(viewModel.nomeRepetido('notebook'), isTrue);
    expect(
      viewModel.nomeRepetido('notebook', ignorarId: viewModel.produtos.last.id),
      isFalse,
    );
  });

  test('erro da API vira mensagem para a tela', () async {
    await viewModel.salvar(notebook);
    api.fora = true;

    await viewModel.carregar();
    expect(viewModel.isLoading, isFalse);
    expect(viewModel.errorMessage, contains('código 500'));

    final erro = await viewModel.salvar(arroz);
    expect(erro, contains('código 500'));
    expect(viewModel.isSaving, isFalse);
  });
}
