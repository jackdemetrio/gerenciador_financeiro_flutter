import 'package:flutter/material.dart';
import '../models/movimentacao.dart';
import '../utils/formatadores.dart';

class MovimentacaoItem extends StatelessWidget {
  final Movimentacao movimentacao;
  final VoidCallback onEditar;
  final VoidCallback onExcluir;

  const MovimentacaoItem({
    super.key,
    required this.movimentacao,
    required this.onEditar,
    required this.onExcluir,
  });

  @override
  Widget build(BuildContext context) {
    final receita = movimentacao.tipo == 'Receita';
    final cor = receita ? Colors.green : Colors.red;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: cor.withValues(alpha: 0.15),
          child: Icon(
            receita
                ? Icons.arrow_downward
                : Icons.arrow_upward,
            color: cor,
          ),
        ),
        title: Text(
          movimentacao.descricao,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(
          '${movimentacao.categoria}\n'
              '${Formatadores.data(movimentacao.data)}',
        ),
        isThreeLine: true,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${receita ? '+' : '-'} '
                  '${Formatadores.moeda(movimentacao.valor)}',
              style: TextStyle(
                color: cor,
                fontWeight: FontWeight.bold,
              ),
            ),
            PopupMenuButton<String>(
              onSelected: (opcao) {
                if (opcao == 'editar') {
                  onEditar();
                } else if (opcao == 'excluir') {
                  onExcluir();
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'editar',
                  child: Text('Editar'),
                ),
                const PopupMenuItem(
                  value: 'excluir',
                  child: Text('Excluir'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}