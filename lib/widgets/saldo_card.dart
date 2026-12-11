import 'package:flutter/material.dart';
import '../utils/formatadores.dart';

class SaldoCard extends StatelessWidget {
  final double saldo;
  final double receitas;
  final double despesas;

  const SaldoCard({
    super.key,
    required this.saldo,
    required this.receitas,
    required this.despesas,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: const Color(0xFF145C46),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.account_balance_wallet,
                color: Colors.white,
                size: 30,
              ),
              const SizedBox(height: 12),
              const Text(
                'Saldo disponível',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                Formatadores.moeda(saldo),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _cardValor(
                'Receitas',
                receitas,
                Colors.green,
                Icons.arrow_downward,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _cardValor(
                'Despesas',
                despesas,
                Colors.red,
                Icons.arrow_upward,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _cardValor(
      String titulo,
      double valor,
      Color cor,
      IconData icone,
      ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icone, color: cor),
            const SizedBox(height: 8),
            Text(titulo),
            const SizedBox(height: 5),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                Formatadores.moeda(valor),
                style: TextStyle(
                  color: cor,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}