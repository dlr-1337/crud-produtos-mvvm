import 'package:shared_preferences/shared_preferences.dart';

import '../models/produto.dart';
import '../services/produto_service.dart';

// Fonte única da verdade dos produtos.
// A API guarda os produtos, mas a listagem pública dela não mostra os objetos
// criados por nós. Por isso o repositório salva no aparelho
// (shared_preferences) os ids dos produtos que este app cadastrou.
class ProdutoRepository {
  ProdutoRepository(this._service);

  final ProdutoService _service;
  static const _chaveIds = 'ids_produtos';

  Future<List<Produto>> listar() async {
    final prefs = await SharedPreferences.getInstance();
    final ids = prefs.getStringList(_chaveIds) ?? [];
    final produtos = await _service.buscarPorIds(ids);
    // Guarda só os ids que ainda existem na API
    await prefs.setStringList(_chaveIds, [for (final p in produtos) p.id!]);
    return produtos;
  }

  Future<Produto> adicionar(Produto produto) async {
    final novo = await _service.criar(produto);
    final prefs = await SharedPreferences.getInstance();
    final ids = prefs.getStringList(_chaveIds) ?? [];
    await prefs.setStringList(_chaveIds, [...ids, novo.id!]);
    return novo;
  }

  Future<Produto> atualizar(Produto produto) => _service.atualizar(produto);

  Future<void> remover(String id) async {
    await _service.remover(id);
    final prefs = await SharedPreferences.getInstance();
    final ids = prefs.getStringList(_chaveIds) ?? [];
    await prefs.setStringList(_chaveIds, ids..remove(id));
  }
}
