import 'package:flutter/material.dart';

/// Paleta de un tema neumorfico (claro u oscuro), tomada del diseño de Figma
/// "Neumorphism Calculator".
class Tema {
  const Tema({
    required this.fondo,
    required this.sombraOscura,
    required this.sombraClara,
    required this.numero,
    required this.funcion,
    required this.operador,
    required this.textoNumero,
    required this.textoFuncion,
    required this.textoExpresion,
    required this.textoResultado,
    required this.iconosBarra,
  });

  final Color fondo;
  final Color sombraOscura;
  final Color sombraClara;
  // Cada tipo de boton tiene dos tonos: [claro, oscuro] para el degradado.
  final List<Color> numero;
  final List<Color> funcion;
  final List<Color> operador;
  final Color textoNumero;
  final Color textoFuncion;
  final Color textoExpresion;
  final Color textoResultado;
  // Color de los iconos de la barra de estado (hora, bateria).
  final Brightness iconosBarra;
}

const temaOscuro = Tema(
  fondo: Color(0xFF22252D),
  sombraOscura: Color(0xFF15171C),
  sombraClara: Color(0xFF333845),
  numero: [Color(0xFF373C49), Color(0xFF2A2E39)],
  funcion: [Color(0xFF6A7487), Color(0xFF4C5466)],
  operador: [Color(0xFFF59E3D), Color(0xFFE27A1E)],
  textoNumero: Colors.white,
  textoFuncion: Colors.white,
  textoExpresion: Color(0xFF7F8696),
  textoResultado: Colors.white,
  iconosBarra: Brightness.light,
);

const temaClaro = Tema(
  fondo: Color(0xFFDFE2EA),
  sombraOscura: Color(0xFFA7AEBF),
  sombraClara: Color(0xFFFFFFFF),
  numero: [Color(0xFFF8F9FB), Color(0xFFE2E5EC)],
  funcion: [Color(0xFFC9D2E1), Color(0xFFA8B3C8)],
  operador: [Color(0xFFEB8A2B), Color(0xFFCD6A12)],
  textoNumero: Color(0xFF2B2F3A),
  textoFuncion: Color(0xFF3C4352),
  textoExpresion: Color(0xFF9AA3B5),
  textoResultado: Color(0xFF1E2129),
  iconosBarra: Brightness.dark,
);

const naranja = Color(0xFFEB8A2B);
const rojoError = Color(0xFFE5533D);
const duracionAnimacion = Duration(milliseconds: 300);

/// Numeros de ancho fijo: los digitos no "bailan" al escribir.
const numerosTabulares = [FontFeature.tabularFigures()];

/// Sombras neumorficas: oscura abajo-derecha y clara arriba-izquierda.
List<BoxShadow> sombrasNeumorficas(
  Tema tema,
  double distancia, {
  double fuerza = 1,
}) => [
  BoxShadow(
    color: tema.sombraOscura.withValues(alpha: 0.8 * fuerza),
    offset: Offset(distancia, distancia),
    blurRadius: distancia * 3,
  ),
  BoxShadow(
    color: tema.sombraClara.withValues(alpha: 0.65 * fuerza),
    offset: Offset(-distancia, -distancia),
    blurRadius: distancia * 3,
  ),
];
