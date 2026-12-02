/// Funciones para mostrar numeros: coma decimal, separador de miles y
/// notacion cientifica legible.
library;

/// Convierte un resultado a texto interno (con punto decimal):
/// enteros sin ".0", maximo 12 cifras significativas y notacion cientifica
/// para numeros muy grandes o muy pequeños.
String mostrarNumero(double numero) {
  if (numero == 0) return '0'; // tambien evita mostrar "-0"
  if (numero.abs() < 1e15 && numero == numero.roundToDouble()) {
    return numero.toInt().toString();
  }
  // Se limitan los decimales para evitar cosas como 0.30000000000000004.
  final redondeado = double.parse(numero.toStringAsPrecision(12));
  if (redondeado.abs() < 1e15 && redondeado == redondeado.roundToDouble()) {
    return redondeado.toInt().toString(); // 0.9999999999999999 -> 1
  }
  if (redondeado.abs() >= 1e15 || redondeado.abs() < 1e-6) {
    final partes = redondeado.toStringAsExponential(11).split('e');
    final mantisa = partes[0]
        .replaceFirst(RegExp(r'0+$'), '')
        .replaceFirst(RegExp(r'\.$'), '');
    return '${mantisa}e${partes[1]}';
  }
  return redondeado.toString();
}

/// Da formato de pantalla a un numero interno:
/// "1234567.5" -> "1.234.567,5" y "1.5e+21" -> "1,5E21".
String formatear(String numero) {
  if (numero.contains('e')) {
    final partes = numero.split('e');
    return '${formatear(partes[0])}E${partes[1].replaceFirst('+', '')}';
  }
  if (!RegExp(r'^-?\d+\.?\d*$').hasMatch(numero)) {
    return numero.replaceAll('.', ',');
  }
  final negativo = numero.startsWith('-');
  final partes = (negativo ? numero.substring(1) : numero).split('.');
  final entero = partes[0].replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => '.',
  );
  final decimales = partes.length > 1 ? ',${partes[1]}' : '';
  return '${negativo ? '-' : ''}$entero$decimales';
}

/// Formatea todos los numeros dentro de una expresion:
/// "sin(1234.5) + 2" -> "sin(1.234,5) + 2".
String formatearExpresion(String expresion) => expresion.replaceAllMapped(
  RegExp(r'\d+(?:\.\d*)?(?:e[+-]\d+)?'),
  (coincidencia) => formatear(coincidencia[0]!),
);
