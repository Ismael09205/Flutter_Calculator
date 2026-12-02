import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../tema.dart';
import 'boton_neumorfico.dart';

/// Panel de operaciones avanzadas, desplegable como en Android.
///
/// Cerrado muestra una fila (√ π xʸ x!) y una flecha; abierto agrega
/// trigonometria, logaritmos y extras. Con INV las funciones cambian a su
/// inversa (sin -> sin¯¹, ln -> eˣ, √ -> x²…).
///
/// SIN ESTADO: si esta abierto, INV y DEG/RAD llegan por parametros; la
/// pantalla decide y lo cierra despues de usar una funcion.
class PanelCientifico extends StatelessWidget {
  const PanelCientifico({
    super.key,
    required this.tema,
    required this.abierto,
    required this.inverso,
    required this.grados,
    required this.ancho,
    required this.alto,
    required this.espacio,
    required this.alTecla,
    required this.alAlternar,
  });

  final Tema tema;
  final bool abierto;
  final bool inverso;
  final bool grados;
  final double ancho;
  final double alto;
  final double espacio;
  final ValueChanged<String> alTecla;
  final VoidCallback alAlternar;

  @override
  Widget build(BuildContext context) {
    final anchoFlecha = alto;
    final anchoBoton = (ancho - anchoFlecha - espacio * 4) / 4;

    Widget boton(
      String tecla, {
      String? etiqueta,
      bool activo = false,
      String? descripcion,
      String? superindice,
    }) {
      return BotonNeumorfico(
        key: Key('boton_$tecla'),
        etiqueta: etiqueta ?? tecla,
        tema: tema,
        tipo: TipoBoton.cientifico,
        ancho: anchoBoton,
        alto: alto,
        tamanoTexto: alto * 0.4,
        activo: activo,
        descripcion: descripcion,
        superindice: superindice,
        alPresionar: () => alTecla(tecla),
      );
    }

    // Fila con un hueco del ancho de la flecha para alinear las columnas.
    Widget fila(List<Widget> botones, {Widget? final_}) => Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        ...botones,
        final_ ?? SizedBox(width: anchoFlecha),
      ],
    );

    final flecha = Tooltip(
      message: abierto ? 'Ocultar funciones' : 'Más funciones',
      child: GestureDetector(
        key: const Key('desplegar_panel'),
        onTap: () {
          HapticFeedback.selectionClick();
          alAlternar();
        },
        child: AnimatedContainer(
          duration: duracionAnimacion,
          width: anchoFlecha,
          height: alto,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: tema.numero,
            ),
            boxShadow: sombrasNeumorficas(tema, 2.5),
          ),
          child: AnimatedRotation(
            turns: abierto ? 0.5 : 0,
            duration: duracionAnimacion,
            child: Icon(Icons.expand_more_rounded, color: naranja),
          ),
        ),
      ),
    );

    return GestureDetector(
      // Deslizar hacia abajo abre el panel; hacia arriba lo cierra.
      onVerticalDragEnd: (detalle) {
        final velocidad = detalle.primaryVelocity ?? 0;
        if ((velocidad > 150 && !abierto) || (velocidad < -150 && abierto)) {
          alAlternar();
        }
      },
      child: Column(
        children: [
          fila([
            inverso
                ? boton('x²', descripcion: 'Al cuadrado')
                : boton('√', descripcion: 'Raíz cuadrada'),
            boton('π', descripcion: 'Pi'),
            boton(
              '^',
              etiqueta: 'x',
              superindice: 'y',
              descripcion: 'Potencia',
            ),
            boton('!', etiqueta: 'x!', descripcion: 'Factorial'),
          ], final_: flecha),
          ClipRect(
            child: AnimatedSize(
              duration: duracionAnimacion,
              curve: Curves.easeOutCubic,
              alignment: Alignment.topCenter,
              child: !abierto
                  ? const SizedBox(width: double.infinity)
                  : Padding(
                      padding: EdgeInsets.only(top: espacio),
                      child: Column(
                        key: const Key('panel_extendido'),
                        children: [
                          fila([
                            boton(
                              'DEG/RAD',
                              etiqueta: grados ? 'DEG' : 'RAD',
                              descripcion: grados
                                  ? 'Grados. Tocar para radianes'
                                  : 'Radianes. Tocar para grados',
                            ),
                            boton(inverso ? 'sin¯¹' : 'sin'),
                            boton(inverso ? 'cos¯¹' : 'cos'),
                            boton(inverso ? 'tan¯¹' : 'tan'),
                          ]),
                          SizedBox(height: espacio),
                          fila([
                            boton(
                              'INV',
                              activo: inverso,
                              descripcion: 'Funciones inversas',
                            ),
                            boton('e', descripcion: 'Número e'),
                            inverso
                                ? boton(
                                    'eˣ',
                                    etiqueta: 'e',
                                    superindice: 'x',
                                    descripcion: 'e elevado a x',
                                  )
                                : boton('ln'),
                            inverso
                                ? boton(
                                    '10ˣ',
                                    etiqueta: '10',
                                    superindice: 'x',
                                    descripcion: '10 elevado a x',
                                  )
                                : boton('log'),
                          ]),
                          SizedBox(height: espacio),
                          fila([
                            boton(
                              'x¯¹',
                              etiqueta: '1/x',
                              descripcion: 'Inverso',
                            ),
                            boton('|x|', descripcion: 'Valor absoluto'),
                            boton('∛', descripcion: 'Raíz cúbica'),
                            boton('±', descripcion: 'Cambiar signo'),
                          ]),
                        ],
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
