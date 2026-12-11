import 'package:intl/intl.dart';

class Formatadores {
  static String moeda(double valor) {
    return NumberFormat.currency(
      locale: 'pt_BR',
      symbol: 'R\$',
      decimalDigits: 2,
    ).format(valor);
  }

  static String data(DateTime data) {
    return DateFormat('dd/MM/yyyy').format(data);
  }
}