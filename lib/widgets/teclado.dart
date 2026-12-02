import 'package:flutter/material.dart';

import '../tema.dart';
import 'boton_neumorfico.dart';

/// Teclado principal: 5 filas hechas con [Column] + [Row].
///
/// SIN ESTADO: todo lo que muestra llega por parametros y avisa de los
/// toques con callbacks; el estado lo guarda la pantalla.
class Teclado extends StatelessWidget {
  const Teclado({
    super.key,
    required this.tema,
    required this.anchoBoton,
    required this.altoBoton,
    required this.espacio,
    required this.operadorActivo,
    required this.alTecla,
    required this.alBorrar,
  });

  static const filas = <List<String>>[
    ['C', '( )', '%', '÷'],
    ['7', '8', '9', '×'],
    ['4', '5', '6', '−'],
    ['1', '2', '3', '+'],
    ['0', '.', '='],
  ];

  final Tema tema;
  // Los botones conservan el ancho; con el panel abierto solo se achica
  // el alto (como en Android).
  final double anchoBoton;
  final double altoBoton;
  final double espacio;

  /// Operador al final de la expresion: se ve hundido.
  final String? operadorActivo;
  final ValueChanged<String> alTecla;

  /// Mantener "C" borra un digito.
  final VoidCallback alBorrar;

  TipoBoton _tipo(String tecla) => switch (tecla) {
    '÷' || '×' || '−' || '+' || '=' => TipoBoton.operador,
    'C' || '( )' || '%' => TipoBoton.funcion,
    _ => TipoBoton.numero,
  };

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final (i, fila) in filas.indexed) ...[
          if (i > 0) SizedBox(height: espacio),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (final tecla in fila)
                BotonNeumorfico(
                  key: Key('boton_$tecla'),
                  etiqueta: tecla,
                  tema: tema,
                  tipo: _tipo(tecla),
                  alto: altoBoton,
                  // El "0" ocupa dos columnas.
                  ancho: tecla == '0' ? anchoBoton * 2 + espacio : anchoBoton,
                  activo: tecla == operadorActivo,
                  tamanoTexto: tecla == '( )' ? altoBoton * 0.24 : null,
                  descripcion: switch (tecla) {
                    'C' => 'Borrar todo. Mantener para borrar un dígito',
                    '( )' => 'Paréntesis',
                    _ => null,
                  },
                  alPresionar: () => alTecla(tecla),
                  alMantener: tecla == 'C' ? alBorrar : null,
                ),
            ],
          ),
        ],
      ],
    );
  }
}
