import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/movimentacao.dart';
import '../utils/formatadores.dart';

class RelatoriosScreen extends StatelessWidget {
  final List<Movimentacao> movimentacoes;
  final DateTime mes;

  const RelatoriosScreen({
    super.key,
    required this.movimentacoes,
    required this.mes,
  });

  static const List<Color> cores = [
    Color(0xFF145C46),
    Colors.orange,
    Colors.blue,
    Colors.purple,
    Colors.pink,
    Colors.teal,
    Colors.indigo,
    Colors.brown,
    Colors.cyan,
    Colors.red,
  ];

  @override
  Widget build(BuildContext context) {
    final receitas = movimentacoes
        .where((m) => m.tipo == 'Receita')
        .fold<double>(0, (total, m) => total + m.valor);

    final despesas = movimentacoes
        .where((m) => m.tipo == 'Despesa')
        .fold<double>(0, (total, m) => total + m.valor);

    final Map<String, double> categorias = {};

    for (final m in movimentacoes) {
      if (m.tipo == 'Despesa') {
        categorias[m.categoria] =
            (categorias[m.categoria] ?? 0) + m.valor;
      }
    }

    final listaCategorias = categorias.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Relatórios financeiros'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            '${mes.month.toString().padLeft(2, '0')}/${mes.year}',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 16),

          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  const Text(
                    'Receitas x Despesas',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 24),

                  SizedBox(
                    height: 220,
                    child: BarChart(
                      BarChartData(
                        minY: 0,
                        maxY: receitas == 0 && despesas == 0
                            ? 100
                            : (receitas > despesas
                            ? receitas
                            : despesas) *
                            1.2,

                        borderData: FlBorderData(
                          show: false,
                        ),

                        titlesData: FlTitlesData(
                          topTitles: const AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: false,
                            ),
                          ),
                          rightTitles: const AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: false,
                            ),
                          ),
                          leftTitles: const AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: false,
                            ),
                          ),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 35,
                              getTitlesWidget: (value, meta) {
                                return Padding(
                                  padding:
                                  const EdgeInsets.only(top: 8),
                                  child: Text(
                                    value == 0
                                        ? 'Receitas'
                                        : 'Despesas',
                                  ),
                                );
                              },
                            ),
                          ),
                        ),

                        barGroups: [
                          BarChartGroupData(
                            x: 0,
                            barRods: [
                              BarChartRodData(
                                toY: receitas,
                                color: Colors.green,
                                width: 55,
                                borderRadius:
                                BorderRadius.circular(6),
                              ),
                            ],
                          ),
                          BarChartGroupData(
                            x: 1,
                            barRods: [
                              BarChartRodData(
                                toY: despesas,
                                color: Colors.red,
                                width: 55,
                                borderRadius:
                                BorderRadius.circular(6),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  Text(
                    'Receitas: ${Formatadores.moeda(receitas)}',
                    style: const TextStyle(
                      color: Colors.green,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    'Despesas: ${Formatadores.moeda(despesas)}',
                    style: const TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  const Text(
                    'Despesas por categoria',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 20),

                  if (listaCategorias.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(20),
                      child: Text(
                        'Nenhuma despesa neste mês.',
                      ),
                    )
                  else ...[
                    SizedBox(
                      height: 220,
                      child: PieChart(
                        PieChartData(
                          centerSpaceRadius: 45,
                          sectionsSpace: 3,
                          sections: List.generate(
                            listaCategorias.length,
                                (index) {
                              final categoria =
                              listaCategorias[index];

                              final porcentagem =
                                  categoria.value /
                                      despesas *
                                      100;

                              return PieChartSectionData(
                                value: categoria.value,
                                color: cores[
                                index % cores.length],
                                radius: 50,
                                title:
                                '${porcentagem.toStringAsFixed(0)}%',
                                titleStyle: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    ...List.generate(
                      listaCategorias.length,
                          (index) {
                        final categoria =
                        listaCategorias[index];

                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: CircleAvatar(
                            radius: 7,
                            backgroundColor:
                            cores[index % cores.length],
                          ),
                          title: Text(categoria.key),
                          trailing: Text(
                            Formatadores.moeda(
                              categoria.value,
                            ),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}