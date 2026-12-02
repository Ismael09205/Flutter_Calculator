import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../tema.dart';
import 'cursor_parpadeante.dart';

/// Pantalla de la calculadora (operacion + resultado).
///
/// - Escribiendo: la expresion en grande con cursor y la vista previa abajo.
/// - Con resultado: la expresion pequeña arriba y "= resultado" en grande.
/// - Con error: la expresion, "Error" en rojo y el motivo.
///
/// Gestos: deslizar de lado borra, deslizar hacia abajo abre el historial y
/// mantener presionado copia.
///
/// SIN ESTADO: muestra textos que ya vienen calculados y formateados.
class Visor extends StatelessWidget {
  const Visor({
    super.key,
    required this.tema,
    required this.expresion,
    required this.principal,
    required this.mensajeError,
    required this.hayResultado,
    required this.hayError,
    required this.grados,
    required this.inverso,
    required this.versionResultado,
    required this.contadorErrores,
    required this.alDeslizarLado,
    required this.alDeslizarAbajo,
    required this.alMantener,
  });

  final Tema tema;
  final String expresion;
  final String principal;
  final String? mensajeError;
  final bool hayResultado;
  final bool hayError;
  final bool grados;
  final bool inverso;
  final int versionResultado;
  final int contadorErrores;
  final VoidCallback alDeslizarLado;
  final VoidCallback alDeslizarAbajo;
  final VoidCallback alMantener;

  bool get _escribiendo => !hayResultado && !hayError;

  Widget _contenido() {
    final textoExpresion = Text(
      expresion,
      key: const Key('expresion'),
      maxLines: 1,
      style: TextStyle(
        fontSize: _escribiendo ? 46 : 22,
        fontWeight: FontWeight.w300,
        color: _escribiendo ? tema.textoResultado : tema.textoExpresion,
        fontFeatures: numerosTabulares,
      ),
    );

    if (_escribiendo) {
      return Column(
        key: const ValueKey('escribiendo'),
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              textoExpresion,
              const CursorParpadeante(color: naranja, alto: 46),
            ],
          ),
          // Vista previa del resultado, en gris.
          Text(
            principal,
            key: const Key('pantalla'),
            maxLines: 1,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w300,
              color: tema.textoExpresion,
              fontFeatures: numerosTabulares,
            ),
          ),
        ],
      );
    }

    return Column(
      key: ValueKey(
        hayError ? 'error_$contadorErrores' : 'resultado_$versionResultado',
      ),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        textoExpresion,
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (hayResultado)
              Padding(
                padding: const EdgeInsets.only(right: 14),
                child: Text(
                  '=',
                  style: TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.w300,
                    color: tema.textoResultado,
                  ),
                ),
              ),
            Text(
              principal,
              key: const Key('pantalla'),
              maxLines: 1,
              style: TextStyle(
                fontSize: hayError ? 56 : 68,
                height: 1.2,
                fontWeight: FontWeight.w300,
                fontFeatures: numerosTabulares,
                color: hayError ? rojoError : tema.textoResultado,
              ),
            ),
          ],
        ),
        if (hayError && mensajeError != null)
          Text(
            mensajeError!,
            key: const Key('mensaje_error'),
            style: const TextStyle(fontSize: 15, color: rojoError),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      key: const Key('zona_pantalla'),
      behavior: HitTestBehavior.opaque,
      onHorizontalDragEnd: (detalle) {
        if ((detalle.primaryVelocity ?? 0).abs() > 150) alDeslizarLado();
      },
      onVerticalDragEnd: (detalle) {
        if ((detalle.primaryVelocity ?? 0) > 200) alDeslizarAbajo();
      },
      onLongPress: alMantener,
      child: Stack(
        children: [
          // Indicadores: unidad de los angulos y si INV esta activo.
          Positioned(
            top: 4,
            left: 4,
            child: Text(
              inverso
                  ? '${grados ? 'DEG' : 'RAD'}   INV'
                  : (grados ? 'DEG' : 'RAD'),
              key: const Key('indicador_angulo'),
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                letterSpacing: 1,
                color: tema.textoExpresion,
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomRight,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.bottomRight,
              // Sacudida cuando aparece un error.
              child: TweenAnimationBuilder<double>(
                key: ValueKey(contadorErrores),
                tween: Tween(begin: 0, end: 1),
                duration: const Duration(milliseconds: 450),
                builder: (_, t, hijo) => Transform.translate(
                  offset: Offset(
                    contadorErrores == 0
                        ? 0
                        : math.sin(t * math.pi * 6) * (1 - t) * 14,
                    0,
                  ),
                  child: hijo,
                ),
                // Al cambiar de modo, el contenido sube con un fundido.
                child: AnimatedSwitcher(
                  duration: duracionAnimacion,
                  switchInCurve: Curves.easeOutCubic,
                  transitionBuilder: (hijo, progreso) => FadeTransition(
                    opacity: progreso,
                    child: SlideTransition(
                      position: Tween(
                        begin: const Offset(0, 0.3),
                        end: Offset.zero,
                      ).animate(progreso),
                      child: hijo,
                    ),
                  ),
                  layoutBuilder: (actual, anteriores) => Stack(
                    alignment: Alignment.bottomRight,
                    children: [...anteriores, ?actual],
                  ),
                  child: _contenido(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
