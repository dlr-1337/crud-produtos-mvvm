import 'package:crud_produtos_mvvm/utils/formatadores.dart';
import 'package:crud_produtos_mvvm/utils/validadores.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('nome', () {
    expect(validarNome(''), 'Informe o nome do produto');
    expect(validarNome('ab'), 'O nome deve ter pelo menos 3 caracteres');
    expect(validarNome('a' * 41), 'O nome deve ter no máximo 40 caracteres');
    expect(validarNome('123'), 'O nome deve conter letras');
    expect(validarNome('  Café  '), isNull);
  });

  test('preço', () {
    expect(validarPreco(''), 'Informe o preço');
    expect(validarPreco('abc'), 'Digite apenas números (ex: 49,90)');
    expect(validarPreco('-5'), 'Digite apenas números (ex: 49,90)');
    expect(validarPreco('1,999'), 'Use no máximo 2 casas decimais');
    expect(validarPreco('0'), 'O preço deve ser maior que zero');
    expect(validarPreco('100000,01'), 'O preço máximo é R\$ 100.000,00');
    expect(validarPreco('49,90'), isNull);
    expect(lerPreco('49,90'), 49.9);
  });

  test('quantidade e categoria', () {
    expect(validarQuantidade(''), 'Informe a quantidade');
    expect(validarQuantidade('2,5'), 'Digite um número inteiro (ex: 10)');
    expect(validarQuantidade('-1'), 'A quantidade não pode ser negativa');
    expect(validarQuantidade('100001'), 'A quantidade máxima é 100.000');
    expect(validarQuantidade('0'), isNull);
    expect(validarCategoria(null), 'Selecione uma categoria');
    expect(validarCategoria('Livros'), isNull);
  });

  test('formatação em reais', () {
    expect(formatarReal(0), 'R\$ 0,00');
    expect(formatarReal(49.9), 'R\$ 49,90');
    expect(formatarReal(1234567.891), 'R\$ 1.234.567,89');
  });
}
