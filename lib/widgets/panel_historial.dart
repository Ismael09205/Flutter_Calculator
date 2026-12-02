import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../logica/formato.dart';
import '../tema.dart';

/// Abre el panel de historial deslizandose desde arriba.
///
/// [historial] usa el formato "expresion|resultado", el mas nuevo al final.
Future<void> mostrarHistorial(
  BuildContext context, {
  required Tema tema,
  required List<String> historial,
  required VoidCallback alBorrarTodo,
  required void Function(String expresion, String resultado) alElegir,
}) {
  HapticFeedback.selectionClick();
  return showGeneralDialog(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Cerrar historial',
    barrierColor: Colors.black.withValues(alpha: 0.3),
    transitionDuration: duracionAnimacion,
    transitionBuilder: (_, entrada, _, panel) => SlideTransition(
      position: Tween(
        begin: const Offset(0, -1),
        end: Offset.zero,
      ).animate(CurvedAnimation(parent: entrada, curve: Curves.easeOutCubic)),
      child: panel,
    ),
    pageBuilder: (_, _, _) => PanelHistorial(
      tema: tema,
      historial: historial,
      alBorrarTodo: alBorrarTodo,
      alElegir: alElegir,
    ),
  );
}

/// Contenido del panel de historial.
///
/// CON ESTADO: la lista se puede vaciar con "Borrar" mientras el panel
/// esta abierto, y el panel tiene que redibujarse solo.
class PanelHistorial extends StatefulWidget {
  const PanelHistorial({
    super.key,
    required this.tema,
    required this.historial,
    required this.alBorrarTodo,
    required this.alElegir,
  });

  final Tema tema;
  final List<String> historial;
  final VoidCallback alBorrarTodo;
  final void Function(String expresion, String resultado) alElegir;

  @override
  State<PanelHistorial> createState() => _PanelHistorialState();
}

class _PanelHistorialState extends State<PanelHistorial> {
  @override
  Widget build(BuildContext context) {
    final tema = widget.tema;
    final historial = widget.historial;
    final alto = MediaQuery.sizeOf(context).height;

    return SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        // Deslizar hacia arriba cierra el panel.
        child: GestureDetector(
          onVerticalDragEnd: (detalle) {
            if ((detalle.primaryVelocity ?? 0) < -200) {
              Navigator.of(context).pop();
            }
          },
          child: Material(
            type: MaterialType.transparency,
            child: Container(
              key: const Key('panel_historial'),
              constraints: BoxConstraints(
                maxWidth: 420,
                maxHeight: alto * 0.65,
              ),
              margin: const EdgeInsets.all(12),
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 10),
              decoration: BoxDecoration(
                color: tema.fondo,
                borderRadius: BorderRadius.circular(28),
                boxShadow: sombrasNeumorficas(tema, 6),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Text(
                        'Historial',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w500,
                          color: tema.textoResultado,
                        ),
                      ),
                      const Spacer(),
                      if (historial.isNotEmpty)
                        TextButton(
                          key: const Key('borrar_historial'),
                          onPressed: () {
                            HapticFeedback.mediumImpact();
                            widget.alBorrarTodo();
                            setState(() {});
                          },
                          style: TextButton.styleFrom(foregroundColor: naranja),
                          child: const Text('Borrar'),
                        ),
                    ],
                  ),
                  if (historial.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 32),
                      child: Text(
                        'Aún no hay operaciones',
                        style: TextStyle(color: tema.textoExpresion),
                      ),
                    )
                  else
                    Flexible(
                      child: ListView.separated(
                        shrinkWrap: true,
                        itemCount: historial.length,
                        separatorBuilder: (_, _) => Divider(
                          height: 1,
                          color: tema.textoExpresion.withValues(alpha: 0.2),
                        ),
                        itemBuilder: (_, i) {
                          // El mas reciente primero.
                          final partes = historial[historial.length - 1 - i]
                              .split('|');
                          return FilaHistorial(
                            tema: tema,
                            expresion: partes[0],
                            resultado: partes[1],
                            alTocar: () {
                              HapticFeedback.selectionClick();
                              Navigator.of(context).pop();
                              widget.alElegir(partes[0], partes[1]);
                            },
                          );
                        },
                      ),
                    ),
                  const SizedBox(height: 8),
                  // Agarradera: indica que se puede deslizar.
                  Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: tema.textoExpresion.withValues(alpha: 0.4),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Una operacion del historial: expresion pequeña y resultado grande.
///
/// SIN ESTADO: solo muestra los datos que recibe.
class FilaHistorial extends StatelessWidget {
  const FilaHistorial({
    super.key,
    required this.tema,
    required this.expresion,
    required this.resultado,
    required this.alTocar,
  });

  final Tema tema;
  final String expresion;
  final String resultado;
  final VoidCallback alTocar;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: alTocar,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              formatearExpresion(expresion),
              style: TextStyle(
                fontSize: 14,
                color: tema.textoExpresion,
                fontFeatures: numerosTabulares,
              ),
            ),
            Text(
              '= ${formatear(resultado)}',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w300,
                color: tema.textoResultado,
                fontFeatures: numerosTabulares,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
