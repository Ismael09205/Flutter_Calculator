import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../tema.dart';

/// Boton redondo pequeño (por ejemplo, el del historial).
///
/// SIN ESTADO: icono, texto de ayuda y accion llegan por parametros.
class BotonRedondo extends StatelessWidget {
  const BotonRedondo({
    super.key,
    required this.tema,
    required this.icono,
    required this.descripcion,
    required this.alTocar,
  });

  final Tema tema;
  final IconData icono;
  final String descripcion;
  final VoidCallback alTocar;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: descripcion,
      child: GestureDetector(
        onTap: () {
          HapticFeedback.selectionClick();
          alTocar();
        },
        child: AnimatedContainer(
          duration: duracionAnimacion,
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: tema.numero,
            ),
            boxShadow: sombrasNeumorficas(tema, 3),
          ),
          child: Icon(icono, size: 20, color: tema.textoExpresion),
        ),
      ),
    );
  }
}

/// Interruptor neumorfico de tema: canal hundido con una perilla que se
/// desliza.
///
/// SIN ESTADO: recibe [modoOscuro] y avisa con [alCambiar]; la pantalla
/// guarda el valor.
class InterruptorTema extends StatelessWidget {
  const InterruptorTema({
    super.key,
    required this.tema,
    required this.modoOscuro,
    required this.alCambiar,
  });

  final Tema tema;
  final bool modoOscuro;
  final VoidCallback alCambiar;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: modoOscuro ? 'Cambiar a tema claro' : 'Cambiar a tema oscuro',
      child: GestureDetector(
        onTap: () {
          HapticFeedback.selectionClick();
          alCambiar();
        },
        child: AnimatedContainer(
          duration: duracionAnimacion,
          width: 68,
          height: 36,
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            // Degradado invertido = efecto de canal hundido.
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color.lerp(tema.fondo, tema.sombraOscura, 0.7)!,
                Color.lerp(tema.fondo, tema.sombraClara, 0.6)!,
              ],
            ),
            border: Border.all(
              color: tema.textoExpresion.withValues(alpha: 0.15),
            ),
          ),
          child: AnimatedAlign(
            duration: duracionAnimacion,
            curve: Curves.easeOutBack,
            alignment: modoOscuro
                ? Alignment.centerRight
                : Alignment.centerLeft,
            child: AnimatedContainer(
              duration: duracionAnimacion,
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: tema.numero,
                ),
                boxShadow: sombrasNeumorficas(tema, 2),
              ),
              child: Icon(
                modoOscuro ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                size: 16,
                color: naranja,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
