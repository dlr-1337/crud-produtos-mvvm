import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

// Imita a API restful-api.dev em memória, para os testes não usarem a internet.
// Guarda em [chamadas] o método e a URL de cada requisição recebida.
class ApiFalsa {
  final Map<String, Map<String, dynamic>> banco = {};
  final List<String> chamadas = [];
  bool fora = false; // true: toda requisição responde 500
  int _proximoId = 1;

  late final MockClient client = MockClient((request) async {
    chamadas.add('${request.method} ${request.url}');
    if (fora) return _resposta({'error': 'fora do ar'}, 500);

    final id = request.url.pathSegments.length > 1
        ? request.url.pathSegments.last
        : null;
    switch (request.method) {
      case 'GET':
        final ids = request.url.queryParametersAll['id'] ?? [];
        return _resposta([
          for (final i in ids)
            if (banco[i] != null) banco[i],
        ], 200);
      case 'POST':
        final novoId = 'id${_proximoId++}';
        banco[novoId] = {'id': novoId, ...jsonDecode(request.body)};
        return _resposta(banco[novoId], 200);
      case 'PUT':
        if (banco[id] == null) return _resposta({'error': 'não existe'}, 404);
        banco[id!] = {'id': id, ...jsonDecode(request.body)};
        return _resposta(banco[id], 200);
      case 'DELETE':
        banco.remove(id);
        return _resposta({'message': 'excluído'}, 200);
    }
    return _resposta({'error': 'método não suportado'}, 405);
  });

  http.Response _resposta(Object? corpo, int status) {
    return http.Response.bytes(
      utf8.encode(jsonEncode(corpo)),
      status,
      headers: {'content-type': 'application/json'},
    );
  }
}
