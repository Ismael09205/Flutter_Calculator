import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'widgets/pantalla_calculadora.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(await crearCalculadora());
}

/// Crea la app cargando antes las preferencias guardadas
/// (historial, tema y DEG/RAD).
Future<Widget> crearCalculadora() async {
  final preferencias = await SharedPreferences.getInstance();
  return CalculadoraApp(preferencias: preferencias);
}

/// Raiz de la app.
///
/// SIN ESTADO: solo configura MaterialApp (titulo y fuente Poppins).
class CalculadoraApp extends StatelessWidget {
  const CalculadoraApp({super.key, required this.preferencias});

  final SharedPreferences preferencias;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Calculadora',
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Poppins',
        // Simbolos matematicos que Poppins no tiene (como ∛) salen de esta fuente.
        fontFamilyFallback: const ['NotoSansMath'],
      ),
      home: PantallaCalculadora(preferencias: preferencias),
    );
  }
}
