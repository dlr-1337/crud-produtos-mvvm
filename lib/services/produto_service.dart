import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/produto.dart';

// Camada mais baixa: só conversa com a API REST, não guarda estado.
class ProdutoService {
  ProdutoService({http.Client? client}) : _client = client ?? http.Client();

  // O client pode ser trocado nos testes por um MockClient
  final http.Client _client;

  final String baseUrl = 'https://api.restful-api.dev/objects';
  final Map<String, String> headers = {
    'Content-Type': 'application/json; charset=UTF-8',
  };

  // GET /objects?id=1&id=2 -> lista com os produtos desses ids
  Future<List<Produto>> buscarPorIds(List<String> ids) async {
    // Sem ids a API devolveria os objetos de exemplo dela, então nem chama
    if (ids.isEmpty) return [];

    final response = await _client.get(
      Uri.parse(baseUrl).replace(queryParameters: {'id': ids}),
    );
    if (response.statusCode == 200) {
      final List<dynamic> jsonList = _corpo(response);
      return jsonList
          .map((item) => Produto.fromJson(item as Map<String, dynamic>))
          .toList();
    } else {
      throw Exception(
        'Falha ao carregar os produtos (código ${response.statusCode})',
      );
    }
  }

  // POST /objects -> devolve o produto criado, já com o id gerado pela API
  Future<Produto> criar(Produto produto) async {
    final response = await _client.post(
      Uri.parse(baseUrl),
      headers: headers,
      body: jsonEncode(produto.toJson()),
    );
    // Essa API responde 200; outras APIs REST costumam responder 201 (Created)
    if (response.statusCode == 200 || response.statusCode == 201) {
      return Produto.fromJson(_corpo(response));
    } else {
      throw Exception(
        'Falha ao cadastrar o produto (código ${response.statusCode})',
      );
    }
  }

  // PUT /objects/{id} -> substitui o produto inteiro
  Future<Produto> atualizar(Produto produto) async {
    final response = await _client.put(
      Uri.parse('$baseUrl/${produto.id}'),
      headers: headers,
      body: jsonEncode(produto.toJson()),
    );
    if (response.statusCode == 200) {
      return Produto.fromJson(_corpo(response));
    } else {
      throw Exception(
        'Falha ao atualizar o produto (código ${response.statusCode})',
      );
    }
  }

  // DELETE /objects/{id}
  Future<void> remover(String id) async {
    final response = await _client.delete(
      Uri.parse('$baseUrl/$id'),
      headers: headers,
    );
    if (response.statusCode != 200) {
      throw Exception(
        'Falha ao excluir o produto (código ${response.statusCode})',
      );
    }
  }

  // Lê o corpo como UTF-8 para os acentos (ex: "Eletrônicos") chegarem certos
  dynamic _corpo(http.Response response) {
    return jsonDecode(utf8.decode(response.bodyBytes));
  }
}
