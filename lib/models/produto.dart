// Categorias aceitas no cadastro (a ordem é a mesma do formulário e da aba Categorias)
const categorias = [
  'Eletrônicos',
  'Alimentos',
  'Vestuário',
  'Livros',
  'Casa',
  'Outros',
];

// Abaixo desse número o produto aparece como "estoque baixo"
const estoqueMinimo = 5;

class Produto {
  final String? id; // null enquanto o produto ainda não foi criado na API
  final String nome;
  final double preco;
  final int quantidade;
  final String categoria;

  const Produto({
    this.id,
    required this.nome,
    required this.preco,
    required this.quantidade,
    required this.categoria,
  });

  bool get estoqueBaixo => quantidade < estoqueMinimo;

  double get valorEmEstoque => preco * quantidade;

  // A API guarda objetos no formato {"id", "name", "data": {...}}
  factory Produto.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>;
    return Produto(
      id: json['id'] as String,
      nome: json['name'] as String,
      preco: (data['preco'] as num).toDouble(),
      quantidade: (data['quantidade'] as num).toInt(),
      categoria: data['categoria'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': nome,
      'data': {
        'preco': preco,
        'quantidade': quantidade,
        'categoria': categoria,
      },
    };
  }
}
