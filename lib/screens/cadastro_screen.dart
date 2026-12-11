import 'package:flutter/material.dart';
import '../models/movimentacao.dart';
import '../database/database_helper.dart';
import '../utils/formatadores.dart';

class CadastroScreen extends StatefulWidget {
  final Movimentacao? movimentacao;

  const CadastroScreen({
    super.key,
    this.movimentacao,
  });

  @override
  State<CadastroScreen> createState() =>
      _CadastroScreenState();
}

class _CadastroScreenState extends State<CadastroScreen> {
  final _formKey = GlobalKey<FormState>();

  final _descricaoController = TextEditingController();
  final _valorController = TextEditingController();

  String _tipo = 'Despesa';
  String _categoria = 'Alimentação';
  DateTime _data = DateTime.now();
  bool _salvando = false;

  final List<String> _categoriasReceita = [
    'Trabalho',
    'Salário',
    'Freelance',
    'Investimentos',
    'Presente',
    'Outros',
  ];

  final List<String> _categoriasDespesa = [
    'Alimentação',
    'Moradia',
    'Transporte',
    'Saúde',
    'Educação',
    'Lazer',
    'Compras',
    'Contas',
    'Assinaturas',
    'Outros',
  ];

  List<String> get _categorias {
    return _tipo == 'Receita'
        ? _categoriasReceita
        : _categoriasDespesa;
  }

  @override
  void initState() {
    super.initState();

    final movimentacao = widget.movimentacao;

    if (movimentacao != null) {
      _descricaoController.text = movimentacao.descricao;
      _valorController.text = movimentacao.valor
          .toStringAsFixed(2)
          .replaceAll('.', ',');

      _tipo = movimentacao.tipo;
      _categoria = movimentacao.categoria;
      _data = movimentacao.data;
    }
  }

  @override
  void dispose() {
    _descricaoController.dispose();
    _valorController.dispose();
    super.dispose();
  }

  Future<void> _selecionarData() async {
    final dataSelecionada = await showDatePicker(
      context: context,
      initialDate: _data,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (dataSelecionada != null && mounted) {
      setState(() {
        _data = dataSelecionada;
      });
    }
  }

  double? _converterValor(String texto) {
    String valor = texto.trim();

    if (valor.contains(',')) {
      valor = valor.replaceAll('.', '');
      valor = valor.replaceAll(',', '.');
    }

    return double.tryParse(valor);
  }

  Future<void> _salvar() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _salvando = true;
    });

    final movimentacao = Movimentacao(
      id: widget.movimentacao?.id,
      descricao: _descricaoController.text.trim(),
      valor: _converterValor(_valorController.text)!,
      tipo: _tipo,
      categoria: _categoria,
      data: _data,
    );

    try {
      if (widget.movimentacao == null) {
        await DatabaseHelper.instance.inserir(movimentacao);
      } else {
        await DatabaseHelper.instance.atualizar(movimentacao);
      }

      if (!mounted) return;

      Navigator.pop(context, true);
    } catch (erro) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Erro ao salvar movimentação.'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _salvando = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final editando = widget.movimentacao != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          editando
              ? 'Editar movimentação'
              : 'Nova movimentação',
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(
                    value: 'Receita',
                    label: Text('Receita'),
                    icon: Icon(Icons.arrow_downward),
                  ),
                  ButtonSegment(
                    value: 'Despesa',
                    label: Text('Despesa'),
                    icon: Icon(Icons.arrow_upward),
                  ),
                ],
                selected: {_tipo},
                onSelectionChanged: (selecionado) {
                  setState(() {
                    _tipo = selecionado.first;
                    _categoria = _categorias.first;
                  });
                },
              ),

              const SizedBox(height: 24),

              TextFormField(
                controller: _descricaoController,
                decoration: const InputDecoration(
                  labelText: 'Descrição',
                  prefixIcon: Icon(Icons.description),
                ),
                validator: (valor) {
                  if (valor == null || valor.trim().isEmpty) {
                    return 'Informe uma descrição';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              TextFormField(
                controller: _valorController,
                keyboardType:
                const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Valor',
                  prefixText: 'R\$ ',
                  prefixIcon: Icon(Icons.attach_money),
                ),
                validator: (valor) {
                  final numero = _converterValor(valor ?? '');

                  if (numero == null ||
                      !numero.isFinite ||
                      numero <= 0) {
                    return 'Informe um valor válido';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 16),

              DropdownButtonFormField<String>(
                key: ValueKey(_tipo),
                initialValue: _categoria,
                decoration: const InputDecoration(
                  labelText: 'Categoria',
                  prefixIcon: Icon(Icons.category),
                ),
                items: _categorias.map((categoria) {
                  return DropdownMenuItem(
                    value: categoria,
                    child: Text(categoria),
                  );
                }).toList(),
                onChanged: (valor) {
                  if (valor != null) {
                    setState(() {
                      _categoria = valor;
                    });
                  }
                },
              ),

              const SizedBox(height: 16),

              OutlinedButton.icon(
                onPressed: _selecionarData,
                icon: const Icon(Icons.calendar_month),
                label: Text(
                  Formatadores.data(_data),
                ),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.all(18),
                ),
              ),

              const SizedBox(height: 30),

              ElevatedButton.icon(
                onPressed: _salvando ? null : _salvar,
                icon: const Icon(Icons.save),
                label: Text(
                  _salvando
                      ? 'Salvando...'
                      : 'Salvar movimentação',
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF145C46),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.all(18),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}