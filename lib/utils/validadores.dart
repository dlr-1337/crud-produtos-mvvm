// Validators do formulário: devolvem a mensagem de erro ou null se estiver ok.
// A primeira regra que falhar vira a mensagem mostrada embaixo do campo.

// Aceita vírgula ou ponto: "49,90" e "49.90" viram 49.9
double? lerPreco(String texto) {
  return double.tryParse(texto.trim().replaceAll(',', '.'));
}

String? validarNome(String? value) {
  final nome = value?.trim() ?? '';
  if (nome.isEmpty) return 'Informe o nome do produto';
  if (nome.length < 3) return 'O nome deve ter pelo menos 3 caracteres';
  if (nome.length > 40) return 'O nome deve ter no máximo 40 caracteres';
  if (!RegExp(r'[a-zA-ZÀ-ÿ]').hasMatch(nome)) {
    return 'O nome deve conter letras';
  }
  return null;
}

String? validarPreco(String? value) {
  final texto = value?.trim() ?? '';
  if (texto.isEmpty) return 'Informe o preço';
  // Só dígitos, com vírgula ou ponto opcional: 49 / 49,9 / 49.90
  if (!RegExp(r'^\d+([.,]\d+)?$').hasMatch(texto)) {
    return 'Digite apenas números (ex: 49,90)';
  }
  if (!RegExp(r'^\d+([.,]\d{1,2})?$').hasMatch(texto)) {
    return 'Use no máximo 2 casas decimais';
  }
  final preco = lerPreco(texto)!;
  if (preco <= 0) return 'O preço deve ser maior que zero';
  if (preco > 100000) return 'O preço máximo é R\$ 100.000,00';
  return null;
}

String? validarQuantidade(String? value) {
  final texto = value?.trim() ?? '';
  if (texto.isEmpty) return 'Informe a quantidade';
  final quantidade = int.tryParse(texto);
  if (quantidade == null) return 'Digite um número inteiro (ex: 10)';
  if (quantidade < 0) return 'A quantidade não pode ser negativa';
  if (quantidade > 100000) return 'A quantidade máxima é 100.000';
  return null;
}

String? validarCategoria(String? value) {
  return value == null ? 'Selecione uma categoria' : null;
}
