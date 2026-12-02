import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:hola_mundo/main.dart' as app;
import 'package:hola_mundo/tema.dart';

void main() {
  // El cursor parpadea sin parar, asi que se avanza un tiempo fijo
  // en lugar de esperar a que terminen todas las animaciones.
  const espera = Duration(milliseconds: 500);

  Future<void> esperar(WidgetTester tester) async {
    await tester.pump(espera);
    await tester.pump(espera);
  }

  Future<void> abrirApp(
    WidgetTester tester, [
    Map<String, Object> guardado = const {},
  ]) async {
    SharedPreferences.setMockInitialValues(guardado);
    await tester.pumpWidget(await app.crearCalculadora());
    await tester.pump();
  }

  Future<void> tocar(WidgetTester tester, String boton) async {
    await tester.tap(find.byKey(Key('boton_$boton')));
    await esperar(tester);
  }

  /// Teclas separadas por espacios; "()" es la tecla de parentesis.
  Future<void> escribir(WidgetTester tester, String teclas) async {
    for (final tecla in teclas.split(' ')) {
      await tocar(tester, tecla == '()' ? '( )' : tecla);
    }
  }

  Future<void> abrirPanel(WidgetTester tester) async {
    await tester.tap(find.byKey(const Key('desplegar_panel')));
    await esperar(tester);
  }

  String texto(WidgetTester tester, String key) =>
      tester.widget<Text>(find.byKey(Key(key))).data!;

  testWidgets('muestra la operacion y el resultado en vivo', (tester) async {
    await abrirApp(tester);

    await escribir(tester, '9 + 9');
    expect(texto(tester, 'expresion'), '9 + 9');
    expect(texto(tester, 'pantalla'), '18'); // vista previa

    await tocar(tester, '=');
    expect(texto(tester, 'expresion'), '9 + 9');
    expect(texto(tester, 'pantalla'), '18');
    expect(find.text('='), findsNWidgets(2)); // boton + pantalla

    // Un operador despues del resultado continua con el.
    await escribir(tester, '× 2');
    expect(texto(tester, 'expresion'), '18 × 2');
    await tocar(tester, '=');
    expect(texto(tester, 'pantalla'), '36');
  });

  testWidgets('respeta la precedencia y los parentesis', (tester) async {
    await abrirApp(tester);

    await escribir(tester, '2 + 3 × 4 =');
    expect(texto(tester, 'pantalla'), '14');

    await escribir(tester, 'C () 2 + 3 () × 4');
    expect(texto(tester, 'expresion'), '(2 + 3) × 4');
    await tocar(tester, '=');
    expect(texto(tester, 'pantalla'), '20');
  });

  testWidgets('separador de miles, coma y porcentaje', (tester) async {
    await abrirApp(tester);

    await escribir(tester, '1 2 3 4 5 6 7 . 5');
    expect(texto(tester, 'expresion'), '1.234.567,5');

    await escribir(tester, 'C 5 0 %');
    expect(texto(tester, 'expresion'), '50%');
    expect(texto(tester, 'pantalla'), '0,5');
  });

  testWidgets('borra al mantener C o deslizar', (tester) async {
    await abrirApp(tester);

    await escribir(tester, '1 2 3');
    await tester.longPress(find.byKey(const Key('boton_C')));
    await esperar(tester);
    expect(texto(tester, 'expresion'), '12');

    await tester.fling(
      find.byKey(const Key('zona_pantalla')),
      const Offset(-200, 0),
      1000,
    );
    await esperar(tester);
    expect(texto(tester, 'expresion'), '1');
  });

  testWidgets('permite numeros negativos', (tester) async {
    await abrirApp(tester);

    await escribir(tester, '− 9 − 1');
    expect(texto(tester, 'expresion'), '-9 − 1');
    await tocar(tester, '=');
    expect(texto(tester, 'pantalla'), '-10');

    await escribir(tester, 'C 9 × − 3 =');
    expect(texto(tester, 'expresion'), '9 × -3');
    expect(texto(tester, 'pantalla'), '-27');

    await escribir(tester, 'C − 5 − − 5 =');
    expect(texto(tester, 'pantalla'), '0');
  });

  testWidgets('no permite indeterminaciones', (tester) async {
    await abrirApp(tester);

    await escribir(tester, '9 ÷ 0 =');
    expect(texto(tester, 'pantalla'), 'Error');
    expect(texto(tester, 'mensaje_error'), 'No se puede dividir entre 0');
    expect(texto(tester, 'expresion'), '9 ÷ 0');

    // Despues de un error, "−" empieza un negativo nuevo.
    await escribir(tester, '− 2 + 5 =');
    expect(texto(tester, 'pantalla'), '3');

    // Los errores no se guardan en el historial.
    final preferencias = await SharedPreferences.getInstance();
    expect(preferencias.getStringList('historial'), ['-2 + 5|3']);
  });

  testWidgets('panel cientifico: se despliega y calcula', (tester) async {
    await abrirApp(tester);

    // Cerrado solo se ve la primera fila.
    expect(find.byKey(const Key('boton_√')), findsOneWidget);
    expect(find.byKey(const Key('boton_sin')), findsNothing);

    await abrirPanel(tester);
    expect(find.byKey(const Key('panel_extendido')), findsOneWidget);

    // sin(30) + 2^3 = 8,5 (en grados).
    await tocar(tester, 'sin');
    // Al usar una funcion el panel se cierra, como en Android.
    expect(find.byKey(const Key('panel_extendido')), findsNothing);
    await escribir(tester, '3 0 () + 2 ^ 3');
    expect(texto(tester, 'expresion'), 'sin(30) + 2^3');
    expect(texto(tester, 'pantalla'), '8,5');
    await tocar(tester, '=');
    expect(texto(tester, 'pantalla'), '8,5');
  });

  testWidgets('INV cambia a funciones inversas y DEG/RAD', (tester) async {
    await abrirApp(tester);
    await abrirPanel(tester);

    await tocar(tester, 'INV');
    expect(find.byKey(const Key('boton_sin¯¹')), findsOneWidget);
    expect(find.byKey(const Key('boton_x²')), findsOneWidget);
    expect(texto(tester, 'indicador_angulo'), 'DEG   INV');

    await tocar(tester, 'sin¯¹');
    await escribir(tester, '1 =');
    expect(texto(tester, 'pantalla'), '90');

    // Cambiar a radianes y que se recuerde.
    await abrirPanel(tester);
    await tocar(tester, 'DEG/RAD');
    expect(texto(tester, 'indicador_angulo'), startsWith('RAD'));
    final preferencias = await SharedPreferences.getInstance();
    expect(preferencias.getBool('grados'), isFalse);
  });

  testWidgets('raiz de negativo da error de dominio', (tester) async {
    await abrirApp(tester);

    await escribir(tester, '√ − 4 =');
    expect(texto(tester, 'pantalla'), 'Error');
    expect(
      texto(tester, 'mensaje_error'),
      'No existe la raíz de un número negativo',
    );
  });

  testWidgets('guarda el historial y permite reutilizarlo', (tester) async {
    await abrirApp(tester);

    await escribir(tester, '2 + 3 =');
    final preferencias = await SharedPreferences.getInstance();
    expect(preferencias.getStringList('historial'), ['2 + 3|5']);

    await tocar(tester, 'C');
    await tester.tap(find.byKey(const Key('abrir_historial')));
    await esperar(tester);
    expect(find.byKey(const Key('panel_historial')), findsOneWidget);

    // Tocar la operacion la vuelve a poner en pantalla.
    await tester.tap(find.text('= 5'));
    await esperar(tester);
    expect(find.byKey(const Key('panel_historial')), findsNothing);
    expect(texto(tester, 'pantalla'), '5');
    expect(texto(tester, 'expresion'), '2 + 3');
  });

  testWidgets('carga el historial guardado y lo puede borrar', (tester) async {
    await abrirApp(tester, {
      'historial': ['10 × 10|100'],
    });

    await tester.tap(find.byKey(const Key('abrir_historial')));
    await esperar(tester);
    expect(find.text('= 100'), findsOneWidget);

    await tester.tap(find.byKey(const Key('borrar_historial')));
    await esperar(tester);
    expect(find.text('Aún no hay operaciones'), findsOneWidget);
    final preferencias = await SharedPreferences.getInstance();
    expect(preferencias.getStringList('historial'), isNull);
  });

  testWidgets('cambia y recuerda el tema', (tester) async {
    await abrirApp(tester, {'modoOscuro': true});

    Color fondo() =>
        (tester
                    .widget<AnimatedContainer>(find.byKey(const Key('fondo')))
                    .decoration
                as BoxDecoration)
            .color!;

    expect(fondo(), temaOscuro.fondo);
    await tester.tap(find.byKey(const Key('cambiar_tema')));
    await esperar(tester);
    expect(fondo(), temaClaro.fondo);

    final preferencias = await SharedPreferences.getInstance();
    expect(preferencias.getBool('modoOscuro'), isFalse);
  });
}
