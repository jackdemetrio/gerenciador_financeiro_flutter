import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/movimentacao.dart';
import '../widgets/saldo_card.dart';
import '../widgets/movimentacao_item.dart';
import 'cadastro_screen.dart';
import 'relatorios_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Movimentacao> _movimentacoes = [];

  bool _carregando = true;
  bool _erro = false;

  DateTime _mesSelecionado = DateTime.now();

  final List<String> _meses = [
    'Janeiro',
    'Fevereiro',
    'Março',
    'Abril',
    'Maio',
    'Junho',
    'Julho',
    'Agosto',
    'Setembro',
    'Outubro',
    'Novembro',
    'Dezembro',
  ];

  @override
  void initState() {
    super.initState();
    _carregarMovimentacoes();
  }

  Future<void> _carregarMovimentacoes() async {
    setState(() {
      _carregando = true;
      _erro = false;
    });

    try {
      final dados = await DatabaseHelper.instance.listar();

      if (!mounted) return;

      setState(() {
        _movimentacoes = dados;
        _carregando = false;
      });
    } catch (erro) {
      if (!mounted) return;

      setState(() {
        _erro = true;
        _carregando = false;
      });
    }
  }

  List<Movimentacao> get _movimentacoesFiltradas {
    return _movimentacoes.where((movimentacao) {
      return movimentacao.data.month ==
          _mesSelecionado.month &&
          movimentacao.data.year ==
              _mesSelecionado.year;
    }).toList();
  }

  double get _receitas {
    return _movimentacoesFiltradas
        .where((m) => m.tipo == 'Receita')
        .fold<double>(0, (total, m) => total + m.valor);
  }

  double get _despesas {
    return _movimentacoesFiltradas
        .where((m) => m.tipo == 'Despesa')
        .fold<double>(0, (total, m) => total + m.valor);
  }

  double get _saldo => _receitas - _despesas;

  void _alterarMes(int quantidade) {
    setState(() {
      _mesSelecionado = DateTime(
        _mesSelecionado.year,
        _mesSelecionado.month + quantidade,
      );
    });
  }

  Future<void> _abrirCadastro({
    Movimentacao? movimentacao,
  }) async {
    final resultado = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => CadastroScreen(
          movimentacao: movimentacao,
        ),
      ),
    );

    if (resultado == true && mounted) {
      await _carregarMovimentacoes();
    }
  }

  Future<void> _excluir(Movimentacao movimentacao) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir movimentação'),
        content: Text(
          'Deseja excluir "${movimentacao.descricao}"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Excluir',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirmar == true && mounted) {
      try {
        await DatabaseHelper.instance.excluir(
          movimentacao.id!,
        );

        if (!mounted) return;

        await _carregarMovimentacoes();

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Movimentação excluída!'),
          ),
        );
      } catch (erro) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Erro ao excluir movimentação.'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gerenciador Financeiro'),
        actions: [
          IconButton(
            icon: const Icon(Icons.bar_chart),
            tooltip: 'Relatórios',
            onPressed: _carregando || _erro
                ? null
                : () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => RelatoriosScreen(
                    movimentacoes: _movimentacoesFiltradas,
                    mes: _mesSelecionado,
                  ),
                ),
              );
            },
          ),
        ],
      ),

      body: _carregando
          ? const Center(
        child: CircularProgressIndicator(),
      )
          : _erro
          ? Center(
        child: Column(
          mainAxisAlignment:
          MainAxisAlignment.center,
          children: [
            const Text(
              'Erro ao carregar movimentações.',
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _carregarMovimentacoes,
              child: const Text('Tentar novamente'),
            ),
          ],
        ),
      )
          : RefreshIndicator(
        onRefresh: _carregarMovimentacoes,
        child: ListView(
          physics:
          const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(
            16, 16, 16, 100,
          ),
          children: [
            Row(
              mainAxisAlignment:
              MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  onPressed: () => _alterarMes(-1),
                  icon: const Icon(
                    Icons.chevron_left,
                  ),
                ),
                Text(
                  '${_meses[_mesSelecionado.month - 1]}'
                      ' / ${_mesSelecionado.year}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  onPressed: () => _alterarMes(1),
                  icon: const Icon(
                    Icons.chevron_right,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            SaldoCard(
              saldo: _saldo,
              receitas: _receitas,
              despesas: _despesas,
            ),

            const SizedBox(height: 24),

            const Text(
              'Movimentações',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 12),

            if (_movimentacoesFiltradas.isEmpty)
              const Padding(
                padding: EdgeInsets.all(30),
                child: Column(
                  children: [
                    Icon(
                      Icons.receipt_long,
                      size: 60,
                      color: Colors.grey,
                    ),
                    SizedBox(height: 12),
                    Text(
                      'Nenhuma movimentação '
                          'neste mês.',
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              )
            else
              ..._movimentacoesFiltradas.map(
                    (movimentacao) => MovimentacaoItem(
                  movimentacao: movimentacao,
                  onEditar: () => _abrirCadastro(
                    movimentacao: movimentacao,
                  ),
                  onExcluir: () =>
                      _excluir(movimentacao),
                ),
              ),
          ],
        ),
      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _abrirCadastro(),
        icon: const Icon(Icons.add),
        label: const Text('Nova movimentação'),
      ),
    );
  }
}