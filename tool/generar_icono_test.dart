// Genera los PNG del icono en assets/icono/. Para regenerarlos:
//   flutter test tool/generar_icono_test.dart --update-goldens
//   dart run flutter_launcher_icons
//   dart run flutter_native_splash:create
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const fondo = Color(0xFF22252D);

// Boton naranja neumorfico con "=" dibujado (sin texto para no depender de fuentes).
Widget boton(double lado, {bool sombras = true}) {
  final r = lado * 0.26;
  return Container(
    width: lado,
    height: lado,
    padding: EdgeInsets.all(lado * 0.065),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(r),
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFF59E3D), Color(0xFFE27A1E)],
      ),
      boxShadow: sombras
          ? [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.5),
                offset: Offset(lado * 0.05, lado * 0.05),
                blurRadius: lado * 0.14,
              ),
              BoxShadow(
                color: const Color(0xFF3A3F4C).withValues(alpha: 0.8),
                offset: Offset(-lado * 0.04, -lado * 0.04),
                blurRadius: lado * 0.12,
              ),
            ]
          : null,
    ),
    child: Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(r * 0.8),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFEA8A2C), Color(0xFFF19536)],
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 0; i < 2; i++) ...[
            if (i == 1) SizedBox(height: lado * 0.1),
            Container(
              width: lado * 0.36,
              height: lado * 0.065,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(lado),
              ),
            ),
          ],
        ],
      ),
    ),
  );
}

Future<void> capturar(WidgetTester tester, Widget w, String archivo) async {
  tester.view.physicalSize = const Size(1024, 1024);
  tester.view.devicePixelRatio = 1;
  debugDisableShadows = false; // las pruebas desactivan el desenfoque
  try {
    await tester.pumpWidget(RepaintBoundary(key: const Key('i'), child: w));
    await expectLater(
      find.byKey(const Key('i')),
      matchesGoldenFile('../assets/icono/$archivo'),
    );
  } finally {
    debugDisableShadows = true;
  }
}

void main() {
  testWidgets(
    'icono completo',
    (t) => capturar(
      t,
      Container(color: fondo, alignment: Alignment.center, child: boton(560)),
      'icono.png',
    ),
  );
  // Android adaptativo y splash: solo el boton (fondo transparente) dentro de
  // la zona segura; sin sombras porque el fondo cambia segun el tema.
  testWidgets(
    'icono frente',
    (t) => capturar(
      t,
      Center(child: boton(400, sombras: false)),
      'icono_frente.png',
    ),
  );
  testWidgets(
    'icono splash',
    (t) => capturar(
      t,
      Center(child: boton(440, sombras: false)),
      'icono_splash.png',
    ),
  );
}
