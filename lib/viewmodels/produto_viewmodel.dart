import 'package:flutter/foundation.dart';

import '../models/produto.dart';
import '../repositories/produto_repository.dart';

// Guarda o estado das telas e a lógica do CRUD.
// As Views só leem os getters e chamam os métodos (comandos) daqui.
class ProdutoViewModel extends ChangeNotifier {
  ProdutoViewModel(this._repository);

  final ProdutoRepository _repository;

  List<Produto> _produtos = [];
  bool isLoading = false;
  bool isSaving = false;
  String? errorMessage;

  // A View recebe a lista sem poder alterá-la diretamente
  List<Produto> get produtos => List.unmodifiable(_produtos);

  // Aba Categorias: só as categorias que têm produto, na ordem do cadastro
  Map<String, List<Produto>> get porCategoria {
    return {
      for (final categoria in categorias)
        if (_produtos.any((p) => p.categoria == categoria))
          categoria: _produtos.where((p) => p.categoria == categoria).toList(),
    };
  }

  // Aba Resumo
  int get totalUnidades => _produtos.fold(0, (soma, p) => soma + p.quantidade);
  double get valorTotal =>
      _produtos.fold(0.0, (soma, p) => soma + p.valorEmEstoque);
  List<Produto> get estoqueBaixo =>
      _produtos.where((p) => p.estoqueBaixo).toList();

  // Usado na validação do formulário para não aceitar nomes repetidos
  bool nomeRepetido(String nome, {String? ignorarId}) {
    return _produtos.any(
      (p) => p.id != ignorarId && p.nome.toLowerCase() == nome.toLowerCase(),
    );
  }

  Future<void> carregar() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners(); // a tela passa a mostrar o carregamento
    try {
      _produtos = await _repository.listar();
      _ordenar();
    } catch (e) {
      errorMessage = _mensagem(e);
    } finally {
      isLoading = false;
      notifyListeners(); // a tela mostra a lista ou o erro
    }
  }

  // Cadastra (produto sem id) ou atualiza (produto com id).
  // Devolve null quando deu certo ou a mensagem de erro.
  // A resposta do POST/PUT já traz o produto salvo, então a lista é atualizada
  // aqui mesmo, sem buscar tudo de novo (a API tem limite diário de acessos).
  Future<String?> salvar(Produto produto) async {
    isSaving = true;
    notifyListeners();
    try {
      if (produto.id == null) {
        _produtos.add(await _repository.adicionar(produto));
      } else {
        final atualizado = await _repository.atualizar(produto);
        final index = _produtos.indexWhere((p) => p.id == atualizado.id);
        _produtos[index] = atualizado;
      }
      _ordenar();
      return null;
    } catch (e) {
      return _mensagem(e);
    } finally {
      isSaving = false;
      notifyListeners();
    }
  }

  // Devolve null quando deu certo ou a mensagem de erro
  Future<String?> remover(Produto produto) async {
    try {
      await _repository.remover(produto.id!);
      _produtos.removeWhere((p) => p.id == produto.id);
      notifyListeners();
      return null;
    } catch (e) {
      return _mensagem(e);
    }
  }

  void _ordenar() {
    _produtos.sort(
      (a, b) => a.nome.toLowerCase().compareTo(b.nome.toLowerCase()),
    );
  }

  String _mensagem(Object erro) {
    final texto = erro.toString().replaceFirst('Exception: ', '');
    // Sem internet o pacote http lança ClientException
    if (texto.contains('ClientException') ||
        texto.contains('SocketException')) {
      return 'Sem conexão com a internet. Verifique a rede e tente de novo.';
    }
    return texto;
  }
}
