/// Estado y reglas de la calculadora: que pasa al presionar cada tecla.
///
/// No usa widgets, asi que se puede probar sin abrir la interfaz.
library;

import 'evaluador.dart';
import 'formato.dart';

/// Teclas de funcion -> pieza que se agrega a la expresion.
const _funcionesPorTecla = {
  'sin': 'sin(',
  'cos': 'cos(',
  'tan': 'tan(',
  'sin¯¹': 'sin¯¹(',
  'cos¯¹': 'cos¯¹(',
  'tan¯¹': 'tan¯¹(',
  'ln': 'ln(',
  'log': 'log(',
  '√': '√(',
  '∛': '∛(',
  '|x|': 'abs(',
};

/// Teclas postfijas -> pieza que se agrega despues del numero.
const _postfijosPorTecla = {'!': '!', '%': '%', 'x²': '²', 'x¯¹': '¯¹'};

class LogicaCalculadora {
  LogicaCalculadora({this.grados = true});

  /// Expresion que se esta escribiendo, pieza por pieza.
  final List<String> _tokens = [];

  /// Resultado del ultimo "=" (null si se esta escribiendo).
  String? _resultado;
  String _expresionResultado = '';

  /// Mensaje del ultimo error (null si no hay error).
  String? _error;

  /// Angulos en grados (DEG) o radianes (RAD).
  bool grados;

  /// INV activo: sin -> sin¯¹, ln -> eˣ, √ -> x²…
  bool inverso = false;

  /// Aumenta con cada resultado nuevo (sirve para animarlo).
  int versionResultado = 0;

  bool get hayResultado => _resultado != null;
  bool get hayError => _error != null;
  bool get escribiendo => !hayResultado && !hayError;
  String? get mensajeError => _error;
  String? get resultado => _resultado;

  /// Texto de la operacion (con punto decimal; se formatea al mostrarlo).
  String get expresion => hayResultado ? _expresionResultado : textoDe(_tokens);

  /// Resultado en vivo mientras se escribe, como en Android.
  String? get vistaPrevia {
    if (!escribiendo || _tokens.isEmpty) return null;
    if (_tokens.length == 1 && esNumero(_tokens.first)) return null;
    try {
      return mostrarNumero(evaluar(cerrarParentesis(_tokens), grados: grados));
    } on ErrorCalculo {
      return null;
    }
  }

  /// Texto grande: resultado, "Error" o la vista previa.
  String get principal {
    if (hayError) return 'Error';
    if (hayResultado) return _resultado!;
    return vistaPrevia ?? '';
  }

  /// Operador al final de la expresion (para resaltarlo en el teclado).
  String? get operadorPendiente =>
      escribiendo &&
          _tokens.isNotEmpty &&
          operadoresBinarios.contains(_tokens.last) &&
          _tokens.last != '^'
      ? _tokens.last
      : null;

  /// Lo que se copia al mantener presionada la pantalla.
  String? get textoParaCopiar {
    if (hayResultado) return _resultado;
    if (hayError) return null;
    return vistaPrevia ??
        (_tokens.length == 1 && esNumero(_tokens.first) ? _tokens.first : null);
  }

  /// Convierte las piezas en texto: ['neg', '9', '−', '1'] -> "-9 − 1".
  static String textoDe(List<String> tokens) {
    final texto = StringBuffer();
    for (final token in tokens) {
      if (token == negativo) {
        texto.write('-');
      } else if (operadoresBinarios.contains(token) && token != '^') {
        texto.write(' $token ');
      } else {
        texto.write(token);
      }
    }
    return texto.toString().trim();
  }

  void limpiar() {
    _tokens.clear();
    _resultado = null;
    _expresionResultado = '';
    _error = null;
  }

  /// Procesa una tecla. Devuelve "expresion|resultado" cuando se calcula
  /// un resultado nuevo (para guardarlo en el historial).
  String? presionar(String tecla) {
    switch (tecla) {
      case 'C':
        limpiar();
        return null;
      case '=':
        return _igual();
      case 'INV':
        inverso = !inverso;
        return null;
      case 'DEG/RAD':
        grados = !grados;
        return null;
    }
    _prepararEntrada(tecla);
    _agregar(tecla);
    return null;
  }

  /// Borra la ultima pieza o el ultimo digito (deslizar o mantener C).
  void borrar() {
    // Despues de un error, borrar quita el error y deja corregir la expresion.
    if (hayError) {
      _error = null;
      return;
    }
    if (hayResultado || _tokens.isEmpty) return;
    final ultimo = _tokens.last;
    if (esNumero(ultimo) && ultimo.length > 1 && !ultimo.contains('e')) {
      final recortado = ultimo.substring(0, ultimo.length - 1);
      if (recortado == '-') {
        _tokens.removeLast();
      } else {
        _tokens.last = recortado;
      }
    } else {
      _tokens.removeLast();
    }
  }

  /// Muestra una operacion del historial como resultado.
  void cargarResultado(String expresion, String resultado) {
    limpiar();
    _expresionResultado = expresion;
    _resultado = resultado;
    versionResultado++;
  }

  // Despues de un resultado o un error se empieza una expresion nueva,
  // salvo con operadores y postfijos, que continuan con el resultado:
  // "18" + "×" -> "18 ×".
  void _prepararEntrada(String tecla) {
    if (hayError) {
      limpiar();
    } else if (hayResultado) {
      final continua =
          operadoresBinarios.contains(tecla) ||
          _postfijosPorTecla.containsKey(tecla) ||
          tecla == '±';
      final anterior = _resultado!;
      limpiar();
      if (continua) _tokens.add(anterior);
    }
  }

  void _agregar(String tecla) {
    if (RegExp(r'^[0-9.]$').hasMatch(tecla)) {
      _agregarDigito(tecla);
    } else if (operadoresBinarios.contains(tecla)) {
      _agregarOperador(tecla);
    } else if (tecla == '( )') {
      _agregarParentesis();
    } else if (constantes.contains(tecla)) {
      _tokens.add(tecla);
    } else if (_funcionesPorTecla.containsKey(tecla)) {
      _tokens.add(_funcionesPorTecla[tecla]!);
    } else if (tecla == 'eˣ') {
      _tokens.addAll(['e', '^', '(']);
    } else if (tecla == '10ˣ') {
      _tokens.addAll(['10', '^', '(']);
    } else if (_postfijosPorTecla.containsKey(tecla)) {
      if (_tokens.isNotEmpty && terminaValor(_tokens.last)) {
        _tokens.add(_postfijosPorTecla[tecla]!);
      }
    } else if (tecla == '±') {
      _cambiarSigno();
    }
  }

  void _agregarDigito(String digito) {
    final ultimo = _tokens.isEmpty ? null : _tokens.last;
    if (ultimo != null && esNumero(ultimo)) {
      if (ultimo.contains('e')) return; // resultado en notacion cientifica
      if (digito == '.') {
        if (!ultimo.contains('.')) _tokens.last = '$ultimo.';
        return;
      }
      if (ultimo.replaceAll(RegExp(r'[-.]'), '').length >= 15) return;
      _tokens.last = switch (ultimo) {
        '0' => digito,
        '-0' => '-$digito',
        _ => '$ultimo$digito',
      };
    } else {
      _tokens.add(digito == '.' ? '0.' : digito);
    }
  }

  // El "−" sin numero antes es el signo del numero que viene: -9, 9 × -3.
  void _agregarOperador(String operador) {
    if (_tokens.isEmpty) {
      if (operador == '−') _tokens.add(negativo);
      return;
    }
    final ultimo = _tokens.last;
    if (ultimo == negativo) {
      // "9 × -" + "÷" -> "9 ÷" (se descarta el signo y se cambia el operador).
      _tokens.removeLast();
      if (_tokens.isNotEmpty && operadoresBinarios.contains(_tokens.last)) {
        _tokens.last = operador;
      }
    } else if (operadoresBinarios.contains(ultimo)) {
      if (operador == '−') {
        _tokens.add(negativo);
      } else {
        _tokens.last = operador;
      }
    } else if (abreParentesis(ultimo)) {
      if (operador == '−') _tokens.add(negativo);
    } else if (terminaValor(ultimo)) {
      _tokens.add(operador);
    }
  }

  // Boton "( )": cierra si hay un parentesis abierto y ya hay un valor;
  // si no, abre uno nuevo.
  void _agregarParentesis() {
    var abiertos = 0;
    for (final token in _tokens) {
      if (abreParentesis(token)) abiertos++;
      if (token == ')') abiertos--;
    }
    final ultimo = _tokens.isEmpty ? null : _tokens.last;
    if (ultimo != null && terminaValor(ultimo) && abiertos > 0) {
      _tokens.add(')');
    } else {
      _tokens.add('(');
    }
  }

  // "±" cambia el signo del ultimo numero, o empieza uno negativo.
  void _cambiarSigno() {
    final ultimo = _tokens.isEmpty ? null : _tokens.last;
    if (ultimo == null ||
        operadoresBinarios.contains(ultimo) ||
        abreParentesis(ultimo)) {
      _tokens.add(negativo);
    } else if (ultimo == negativo) {
      _tokens.removeLast();
    } else if (esNumero(ultimo) && ultimo.startsWith('-')) {
      _tokens.last = ultimo.substring(1);
    } else if (esNumero(ultimo) || constantes.contains(ultimo)) {
      final indice = _tokens.length - 1;
      if (indice > 0 && _tokens[indice - 1] == negativo) {
        _tokens.removeAt(indice - 1);
      } else {
        _tokens.insert(indice, negativo);
      }
    }
  }

  String? _igual() {
    if (!escribiendo || _tokens.isEmpty) return null;
    if (_tokens.length == 1 && esNumero(_tokens.first)) return null;

    // Se ignoran operadores sueltos al final y se cierran los parentesis.
    var lista = List.of(_tokens);
    while (lista.isNotEmpty &&
        (operadoresBinarios.contains(lista.last) || lista.last == negativo)) {
      lista.removeLast();
    }
    if (lista.isEmpty) return null;
    lista = cerrarParentesis(lista);

    try {
      final valor = evaluar(lista, grados: grados);
      _expresionResultado = textoDe(lista);
      _resultado = mostrarNumero(valor);
      _tokens.clear();
      versionResultado++;
      return '$_expresionResultado|$_resultado';
    } on ErrorCalculo catch (error) {
      _tokens
        ..clear()
        ..addAll(lista);
      _error = error.mensaje;
      return null;
    }
  }
}
