/// Evaluador de expresiones de la calculadora.
///
/// Recibe la expresion como lista de piezas ("tokens"), por ejemplo
/// `['sin(', '30', ')', '+', '2', '^', '3']`, y la calcula respetando:
///
/// 1. Parentesis y funciones: `( )`, `sin( )`, `√( )`…
/// 2. Postfijos: `5!`, `50%`, `3²`, `4¯¹`
/// 3. Potencias (de derecha a izquierda): `2^3^2 = 2^9`
/// 4. Signo negativo: `-2^2 = -4` (como en Android)
/// 5. Multiplicacion y division, incluida la implicita: `2π`, `3(1+2)`
/// 6. Suma y resta
///
/// Las indeterminaciones y operaciones invalidas lanzan [ErrorCalculo].
library;

import 'dart:math' as math;

/// Error con un mensaje claro para mostrar al usuario.
class ErrorCalculo implements Exception {
  const ErrorCalculo(this.mensaje);

  final String mensaje;

  @override
  String toString() => 'ErrorCalculo: $mensaje';
}

const mensajeDivisionCero = 'No se puede dividir entre 0';
const mensajeIncompleta = 'Expresión incompleta';
const mensajeDemasiadoGrande = 'Número demasiado grande';

/// Funciones: siempre terminan en "(" y se cierran con ")".
const funciones = {
  'sin(',
  'cos(',
  'tan(',
  'sin¯¹(',
  'cos¯¹(',
  'tan¯¹(',
  'ln(',
  'log(',
  '√(',
  '∛(',
  'abs(',
};
const operadoresBinarios = {'+', '−', '×', '÷', '^'};
const postfijos = {'!', '%', '²', '¯¹'};
const constantes = {'π', 'e'};

/// Signo negativo (se muestra como "-", distinto del operador resta "−").
const negativo = 'neg';

final _patronNumero = RegExp(r'^-?(\d+\.?\d*|\.\d+)(e[+-]?\d+)?$');

bool esNumero(String token) => _patronNumero.hasMatch(token);

/// Piezas con las que puede empezar un valor.
bool iniciaValor(String token) =>
    esNumero(token) ||
    constantes.contains(token) ||
    token == '(' ||
    funciones.contains(token);

/// Piezas con las que puede terminar un valor.
bool terminaValor(String token) =>
    esNumero(token) ||
    constantes.contains(token) ||
    token == ')' ||
    postfijos.contains(token);

bool abreParentesis(String token) => token == '(' || funciones.contains(token);

/// Agrega los ")" que falten al final, como hace Android.
List<String> cerrarParentesis(List<String> tokens) {
  var abiertos = 0;
  for (final token in tokens) {
    if (abreParentesis(token)) abiertos++;
    if (token == ')') abiertos--;
  }
  return [...tokens, for (var i = 0; i < abiertos; i++) ')'];
}

/// Calcula la expresion. [grados] indica si los angulos estan en grados
/// (DEG) o en radianes (RAD).
double evaluar(List<String> tokens, {required bool grados}) {
  final analizador = _Analizador(tokens, grados);
  final resultado = analizador.expresion();
  if (!analizador.termino) {
    throw const ErrorCalculo(mensajeIncompleta);
  }
  if (resultado.isNaN) {
    throw const ErrorCalculo('El resultado no es un número real');
  }
  if (!resultado.isFinite) {
    throw const ErrorCalculo(mensajeDemasiadoGrande);
  }
  return resultado;
}

/// Analizador recursivo: cada metodo resuelve un nivel de precedencia.
class _Analizador {
  _Analizador(this.tokens, this.grados);

  final List<String> tokens;
  final bool grados;
  int posicion = 0;

  bool get termino => posicion >= tokens.length;
  String? get actual => termino ? null : tokens[posicion];

  String siguiente() {
    if (termino) throw const ErrorCalculo(mensajeIncompleta);
    return tokens[posicion++];
  }

  // Nivel 6: suma y resta.
  double expresion() {
    var valor = producto();
    while (actual == '+' || actual == '−') {
      final operador = siguiente();
      final derecho = producto();
      valor = operador == '+' ? valor + derecho : valor - derecho;
    }
    return valor;
  }

  // Nivel 5: multiplicacion, division y multiplicacion implicita (2π, 3(1+2)).
  double producto() {
    var valor = signo();
    while (true) {
      final token = actual;
      if (token == '×') {
        siguiente();
        valor *= signo();
      } else if (token == '÷') {
        siguiente();
        final divisor = signo();
        if (divisor == 0) throw const ErrorCalculo(mensajeDivisionCero);
        valor /= divisor;
      } else if (token != null && iniciaValor(token)) {
        valor *= signo();
      } else {
        return valor;
      }
    }
  }

  // Nivel 4: signo negativo.
  double signo() {
    if (actual == negativo) {
      siguiente();
      return -signo();
    }
    return potencia();
  }

  // Nivel 3: potencias, de derecha a izquierda.
  double potencia() {
    final base = postfijo();
    if (actual != '^') return base;
    siguiente();
    final exponente = signo();
    if (base == 0 && exponente == 0) {
      throw const ErrorCalculo('0⁰ es una indeterminación');
    }
    if (base == 0 && exponente < 0) {
      throw const ErrorCalculo(mensajeDivisionCero);
    }
    final resultado = math.pow(base, exponente).toDouble();
    if (resultado.isNaN) {
      throw const ErrorCalculo('El resultado no es un número real');
    }
    return resultado;
  }

  // Nivel 2: postfijos (5!, 50%, 3², 4¯¹).
  double postfijo() {
    var valor = primario();
    while (actual != null && postfijos.contains(actual)) {
      valor = switch (siguiente()) {
        '!' => _factorial(valor),
        '%' => valor / 100,
        '²' => valor * valor,
        _ =>
          valor == 0
              ? throw const ErrorCalculo(mensajeDivisionCero)
              : 1 / valor,
      };
    }
    return valor;
  }

  // Nivel 1: numeros, constantes, parentesis y funciones.
  double primario() {
    final token = siguiente();
    if (esNumero(token)) {
      return double.parse(token.endsWith('.') ? '${token}0' : token);
    }
    if (token == 'π') return math.pi;
    if (token == 'e') return math.e;
    if (abreParentesis(token)) {
      final valor = expresion();
      if (siguiente() != ')') throw const ErrorCalculo(mensajeIncompleta);
      return token == '(' ? valor : _funcion(token, valor);
    }
    throw const ErrorCalculo(mensajeIncompleta);
  }

  double _aRadianes(double angulo) => grados ? angulo * math.pi / 180 : angulo;
  double _desdeRadianes(double angulo) =>
      grados ? angulo * 180 / math.pi : angulo;

  // Evita mostrar 1,2E-16 en lugar de 0 (por ejemplo sin(180°)).
  double _limpiar(double valor) => valor.abs() < 1e-12 ? 0 : valor;

  double _funcion(String nombre, double x) {
    switch (nombre) {
      case 'sin(':
        return _limpiar(math.sin(_aRadianes(x)));
      case 'cos(':
        return _limpiar(math.cos(_aRadianes(x)));
      case 'tan(':
        final noDefinida = grados
            ? (x - 90) % 180 == 0
            : math.cos(x).abs() < 1e-12;
        if (noDefinida) {
          throw const ErrorCalculo('La tangente no existe en ese ángulo');
        }
        return _limpiar(math.tan(_aRadianes(x)));
      case 'sin¯¹(':
      case 'cos¯¹(':
        if (x.abs() > 1) {
          throw ErrorCalculo(
            '${nombre.substring(0, 5)} solo acepta valores entre -1 y 1',
          );
        }
        return _desdeRadianes(nombre == 'sin¯¹(' ? math.asin(x) : math.acos(x));
      case 'tan¯¹(':
        return _desdeRadianes(math.atan(x));
      case 'ln(':
      case 'log(':
        if (x <= 0) {
          throw const ErrorCalculo('El logaritmo solo existe para números > 0');
        }
        return nombre == 'ln(' ? math.log(x) : math.log(x) / math.ln10;
      case '√(':
        if (x < 0) {
          throw const ErrorCalculo('No existe la raíz de un número negativo');
        }
        return math.sqrt(x);
      case '∛(':
        final raiz = math.pow(x.abs(), 1 / 3).toDouble();
        return x < 0 ? -raiz : raiz;
      case 'abs(':
        return x.abs();
    }
    throw const ErrorCalculo(mensajeIncompleta);
  }

  double _factorial(double n) {
    if (n < 0 || n != n.roundToDouble()) {
      throw const ErrorCalculo('El factorial solo acepta enteros ≥ 0');
    }
    if (n > 170) throw const ErrorCalculo(mensajeDemasiadoGrande);
    var resultado = 1.0;
    for (var i = 2; i <= n; i++) {
      resultado *= i;
    }
    return resultado;
  }
}
