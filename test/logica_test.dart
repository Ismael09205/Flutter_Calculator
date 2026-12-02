import 'package:flutter_test/flutter_test.dart';
import 'package:hola_mundo/logica/calculadora.dart';
import 'package:hola_mundo/logica/evaluador.dart';
import 'package:hola_mundo/logica/formato.dart';

/// Presiona las teclas separadas por espacios y devuelve la logica.
LogicaCalculadora teclear(String teclas, {bool grados = true}) {
  final logica = LogicaCalculadora(grados: grados);
  for (final tecla in teclas.split(' ')) {
    logica.presionar(tecla == '()' ? '( )' : tecla);
  }
  return logica;
}

/// Teclea y presiona "=": devuelve el resultado o el mensaje de error.
String calcular(String teclas, {bool grados = true}) {
  final logica = teclear('$teclas =', grados: grados);
  return logica.hayError ? 'Error: ${logica.mensajeError}' : logica.principal;
}

void main() {
  group('precedencia y parentesis', () {
    test('multiplicacion antes que suma', () {
      expect(calcular('2 + 3 × 4'), '14');
    });
    test('parentesis', () {
      expect(calcular('() 2 + 3 () × 4'), '20');
    });
    test('parentesis sin cerrar se cierran solos', () {
      expect(calcular('() 2 + 3'), '5');
    });
    test('multiplicacion implicita', () {
      expect(calcular('2 π'), mostrarNumero(2 * 3.141592653589793));
      expect(calcular('3 () 1 + 2'), '9');
    });
    test('potencias de derecha a izquierda', () {
      expect(calcular('2 ^ 3 ^ 2'), '512');
    });
    test('el signo negativo va despues de la potencia: -2^2 = -4', () {
      expect(calcular('− 2 ^ 2'), '-4');
      expect(calcular('2 ^ − 1'), '0.5');
    });
  });

  group('negativos', () {
    test('-9 − 1 = -10', () => expect(calcular('− 9 − 1'), '-10'));
    test('9 × -3 = -27', () => expect(calcular('9 × − 3'), '-27'));
    test('-5 − -5 = 0', () => expect(calcular('− 5 − − 5'), '0'));
    test('± cambia el signo del ultimo numero', () {
      expect(calcular('5 ±'), '-5');
      expect(teclear('5 ± ± =').expresion, '5');
      expect(calcular('2 + 3 ±'), '-1');
    });
  });

  group('funciones', () {
    test('trigonometria en grados', () {
      expect(calcular('sin 3 0'), '0.5');
      expect(calcular('cos 6 0'), '0.5');
      expect(calcular('tan 4 5'), '1');
      expect(calcular('sin 1 8 0'), '0');
    });
    test('inversas en grados', () {
      expect(calcular('sin¯¹ 1'), '90');
      expect(calcular('cos¯¹ 0'), '90');
      expect(calcular('tan¯¹ 1'), '45');
    });
    test('trigonometria en radianes', () {
      expect(calcular('sin π ÷ 2', grados: false), '1');
      expect(calcular('cos π', grados: false), '-1');
    });
    test('logaritmos y exponenciales', () {
      expect(calcular('log 1 0 0 0'), '3');
      expect(calcular('ln e'), '1');
      expect(calcular('eˣ 0'), '1');
      expect(calcular('10ˣ 3'), '1000');
    });
    test('raices, potencias y postfijos', () {
      expect(calcular('√ 8 1'), '9');
      expect(calcular('∛ 2 7'), '3');
      expect(calcular('∛ − 8'), '-2');
      expect(calcular('5 x²'), '25');
      expect(calcular('4 x¯¹'), '0.25');
      expect(calcular('5 !'), '120');
      expect(calcular('5 0 %'), '0.5');
      expect(calcular('|x| − 7'), '7');
    });
    test('ejemplo combinado: sin(30) + 2^3 = 8,5', () {
      expect(calcular('sin 3 0 () + 2 ^ 3'), '8.5');
    });
  });

  group('indeterminaciones y errores', () {
    test('division entre 0', () {
      expect(calcular('9 ÷ 0'), 'Error: $mensajeDivisionCero');
      expect(calcular('0 ÷ 0'), 'Error: $mensajeDivisionCero');
      expect(calcular('0 x¯¹'), 'Error: $mensajeDivisionCero');
      expect(calcular('0 ^ − 1'), 'Error: $mensajeDivisionCero');
    });
    test('0^0 es indeterminado', () {
      expect(calcular('0 ^ 0'), startsWith('Error: 0⁰'));
    });
    test('dominios', () {
      expect(calcular('√ − 4'), startsWith('Error'));
      expect(calcular('ln 0'), startsWith('Error'));
      expect(calcular('log − 1'), startsWith('Error'));
      expect(calcular('sin¯¹ 2'), startsWith('Error'));
      expect(calcular('tan 9 0'), startsWith('Error'));
      expect(calcular('() − 3 () !'), startsWith('Error'));
      expect(calcular('2 . 5 !'), startsWith('Error'));
      expect(calcular('() − 8 () ^ 0 . 5'), startsWith('Error'));
    });
    test('numeros demasiado grandes', () {
      expect(calcular('1 7 1 !'), 'Error: $mensajeDemasiadoGrande');
      expect(calcular('1 0 ^ 4 0 0'), 'Error: $mensajeDemasiadoGrande');
    });
    test('borrar despues de un error deja corregir la expresion', () {
      final logica = teclear('9 ÷ 0 =');
      expect(logica.hayError, isTrue);
      logica.borrar(); // quita el error
      logica.borrar(); // borra el 0
      logica.presionar('3');
      logica.presionar('=');
      expect(logica.principal, '3');
    });
  });

  group('vista previa y resultado', () {
    test('muestra el resultado en vivo', () {
      final logica = teclear('9 + 9');
      expect(logica.expresion, '9 + 9');
      expect(logica.vistaPrevia, '18');
    });
    test('no hay vista previa con un numero solo o incompleto', () {
      expect(teclear('9').vistaPrevia, isNull);
      expect(teclear('9 +').vistaPrevia, isNull);
    });
    test('un operador despues del resultado continua con el', () {
      expect(calcular('5 + 5 = × 2'), '20');
    });
    test('un digito despues del resultado empieza de nuevo', () {
      expect(calcular('5 + 5 = 2 + 1'), '3');
    });
    test('devuelve la entrada para el historial', () {
      final logica = teclear('2 + 3');
      expect(logica.presionar('='), '2 + 3|5');
    });
  });

  group('formato', () {
    test('miles, coma y notacion cientifica', () {
      expect(formatear('1234567.5'), '1.234.567,5');
      expect(formatear('-1234'), '-1.234');
      expect(formatear(mostrarNumero(1.5e21)), '1,5E21');
      expect(formatearExpresion('sin(1234.5) + 2'), 'sin(1.234,5) + 2');
    });
  });
}
