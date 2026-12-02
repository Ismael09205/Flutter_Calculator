import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../tema.dart';

/// Tipos de boton: cada uno tiene sus colores.
enum TipoBoton { numero, funcion, operador, cientifico }

/// Boton con relieve neumorfico (dos sombras + cara interior biselada).
///
/// CON ESTADO: recuerda si el dedo lo esta presionando. Asi, al tocarlo
/// solo se redibuja este boton y no toda la pantalla.
class BotonNeumorfico extends StatefulWidget {
  const BotonNeumorfico({
    super.key,
    required this.etiqueta,
    required this.tema,
    required this.tipo,
    required this.ancho,
    required this.alto,
    required this.alPresionar,
    this.alMantener,
    this.activo = false,
    this.tamanoTexto,
    this.descripcion,
    this.superindice,
  });

  final String etiqueta;
  final Tema tema;
  final TipoBoton tipo;
  final double ancho;
  final double alto;
  final VoidCallback alPresionar;

  /// Accion al mantener presionado (opcional).
  final VoidCallback? alMantener;

  /// Se ve "hundido" aunque no se este tocando (operador pendiente, INV…).
  final bool activo;
  final double? tamanoTexto;

  /// Texto para lectores de pantalla (por defecto, la etiqueta).
  final String? descripcion;

  /// Texto pequeño y elevado despues de la etiqueta: "x" + "y" = xʸ.
  final String? superindice;

  @override
  State<BotonNeumorfico> createState() => _BotonNeumorficoState();
}

class _BotonNeumorficoState extends State<BotonNeumorfico> {
  bool _presionado = false;

  double _tamanoTexto(bool esOperador) =>
      widget.tamanoTexto ??
      (esOperador ? widget.alto * 0.36 : widget.alto * 0.26);

  void _cambiarPresionado(bool valor) {
    if (_presionado != valor) setState(() => _presionado = valor);
  }

  @override
  Widget build(BuildContext context) {
    final tema = widget.tema;
    final colores = switch (widget.tipo) {
      TipoBoton.operador => tema.operador,
      TipoBoton.funcion => tema.funcion,
      TipoBoton.numero || TipoBoton.cientifico => tema.numero,
    };
    final colorTexto = switch (widget.tipo) {
      TipoBoton.operador => Colors.white,
      TipoBoton.funcion => tema.textoFuncion,
      TipoBoton.numero => tema.textoNumero,
      TipoBoton.cientifico => widget.activo ? naranja : tema.textoFuncion,
    };
    final esOperador = widget.tipo == TipoBoton.operador;
    final hundido = _presionado || widget.activo;
    final alto = widget.alto;
    final distancia = alto * 0.06;
    final radio = alto * 0.24;

    return Semantics(
      button: true,
      label: widget.descripcion ?? widget.etiqueta,
      child: GestureDetector(
        onTapDown: (_) {
          HapticFeedback.lightImpact();
          _cambiarPresionado(true);
        },
        onTapCancel: () => _cambiarPresionado(false),
        onTapUp: (_) {
          _cambiarPresionado(false);
          widget.alPresionar();
        },
        onLongPress: widget.alMantener == null
            ? null
            : () {
                HapticFeedback.mediumImpact();
                _cambiarPresionado(false);
                widget.alMantener!();
              },
        // Pequeño rebote al presionar.
        child: AnimatedScale(
          scale: _presionado ? 0.94 : 1,
          duration: const Duration(milliseconds: 180),
          curve: _presionado ? Curves.easeOut : Curves.easeOutBack,
          child: AnimatedContainer(
            duration: duracionAnimacion,
            curve: Curves.easeOut,
            width: widget.ancho,
            height: alto,
            padding: EdgeInsets.all(alto * 0.065),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(radio),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: hundido ? colores.reversed.toList() : colores,
              ),
              boxShadow: sombrasNeumorficas(
                tema,
                hundido ? distancia * 0.3 : distancia,
                fuerza: hundido ? 0.4 : 1,
              ),
            ),
            // Cara interior: degradado inverso que da el bisel.
            child: AnimatedContainer(
              duration: duracionAnimacion,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(radio * 0.8),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: hundido
                      ? colores
                      : [
                          Color.lerp(colores[0], colores[1], 0.55)!,
                          Color.lerp(colores[0], colores[1], 0.25)!,
                        ],
                ),
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text.rich(
                  TextSpan(
                    text: widget.etiqueta,
                    children: [
                      // Superindice dibujado pequeño y elevado (xʸ, eˣ…).
                      if (widget.superindice != null)
                        WidgetSpan(
                          alignment: PlaceholderAlignment.aboveBaseline,
                          baseline: TextBaseline.alphabetic,
                          child: Padding(
                            padding: EdgeInsets.only(
                              left: 1,
                              bottom: _tamanoTexto(esOperador) * 0.45,
                            ),
                            child: Text(
                              widget.superindice!,
                              style: TextStyle(
                                fontSize: _tamanoTexto(esOperador) * 0.62,
                                color: colorTexto,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  maxLines: 1,
                  style: TextStyle(
                    fontSize: _tamanoTexto(esOperador),
                    fontWeight: esOperador ? FontWeight.w300 : FontWeight.w400,
                    color: colorTexto,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
