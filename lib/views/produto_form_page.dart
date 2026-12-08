import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/produto.dart';
import '../utils/validadores.dart';
import '../viewmodels/produto_viewmodel.dart';
import 'widgets/produto_card.dart';

// Abre o formulário (novo ou edição) e mostra a mensagem que ele devolver
Future<void> abrirFormulario(BuildContext context, {Produto? produto}) async {
  final messenger = ScaffoldMessenger.of(context);
  final mensagem = await Navigator.push<String>(
    context,
    MaterialPageRoute(builder: (context) => ProdutoFormPage(produto: produto)),
  );
  if (mensagem == null) return;
  messenger
    ..removeCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(mensagem)));
}

// Mesma tela para cadastrar (produto == null) e editar
class ProdutoFormPage extends StatefulWidget {
  const ProdutoFormPage({super.key, this.produto});

  final Produto? produto;

  @override
  State<ProdutoFormPage> createState() => _ProdutoFormPageState();
}

class _ProdutoFormPageState extends State<ProdutoFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nomeController;
  late final TextEditingController _precoController;
  late final TextEditingController _quantidadeController;
  String? _categoria;

  bool get _editando => widget.produto != null;

  @override
  void initState() {
    super.initState();
    final produto = widget.produto;
    _nomeController = TextEditingController(text: produto?.nome);
    _precoController = TextEditingController(
      text: produto?.preco.toStringAsFixed(2).replaceAll('.', ','),
    );
    _quantidadeController = TextEditingController(
      text: produto?.quantidade.toString(),
    );
    _categoria = produto?.categoria;
  }

  @override
  void dispose() {
    _nomeController.dispose();
    _precoController.dispose();
    _quantidadeController.dispose();
    super.dispose();
  }

  // Regras do nome + não aceitar um nome que já existe na lista
  String? _validarNome(String? value) {
    final erro = validarNome(value);
    if (erro != null) return erro;
    final repetido = context.read<ProdutoViewModel>().nomeRepetido(
      value!.trim(),
      ignorarId: widget.produto?.id,
    );
    return repetido ? 'Já existe um produto com esse nome' : null;
  }

  Future<void> _salvar() async {
    // validate() roda os validators e mostra o erro embaixo de cada campo
    if (!_formKey.currentState!.validate()) return;

    final produto = Produto(
      id: widget.produto?.id,
      nome: _nomeController.text.trim(),
      preco: lerPreco(_precoController.text)!,
      quantidade: int.parse(_quantidadeController.text.trim()),
      categoria: _categoria!,
    );
    final erro = await context.read<ProdutoViewModel>().salvar(produto);
    if (!mounted) return;

    if (erro == null) {
      Navigator.pop(
        context,
        _editando ? 'Produto atualizado' : 'Produto cadastrado',
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(erro)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final salvando = context.watch<ProdutoViewModel>().isSaving;

    return Scaffold(
      appBar: AppBar(
        title: Text(_editando ? 'Editar produto' : 'Novo produto'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _nomeController,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Nome do produto',
                  prefixIcon: Icon(Icons.label_outline),
                  border: OutlineInputBorder(),
                ),
                validator: _validarNome,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _precoController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Preço (ex: 49,90)',
                  prefixText: 'R\$ ',
                  prefixIcon: Icon(Icons.payments_outlined),
                  border: OutlineInputBorder(),
                ),
                validator: validarPreco,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _quantidadeController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Quantidade em estoque',
                  prefixIcon: Icon(Icons.inventory_2_outlined),
                  border: OutlineInputBorder(),
                ),
                validator: validarQuantidade,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _categoria,
                decoration: const InputDecoration(
                  labelText: 'Categoria',
                  prefixIcon: Icon(Icons.category_outlined),
                  border: OutlineInputBorder(),
                ),
                items: [
                  for (final categoria in categorias)
                    DropdownMenuItem(
                      value: categoria,
                      child: Row(
                        children: [
                          Icon(iconeDaCategoria(categoria), size: 20),
                          const SizedBox(width: 12),
                          Text(categoria),
                        ],
                      ),
                    ),
                ],
                onChanged: (value) => setState(() => _categoria = value),
                validator: validarCategoria,
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  // Desabilitado enquanto espera a resposta da API
                  onPressed: salvando ? null : _salvar,
                  icon: salvando
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.check),
                  label: Text(_editando ? 'Salvar alterações' : 'Cadastrar'),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
