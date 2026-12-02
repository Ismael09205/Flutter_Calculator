import 'package:flutter/material.dart';

/// Cursor que parpadea al final de la expresion mientras se escribe.
///
/// CON ESTADO: guarda un [AnimationController] que debe sobrevivir entre
/// redibujados y liberarse en [State.dispose].
class CursorParpadeante extends StatefulWidget {
  const CursorParpadeante({super.key, required this.color, required this.alto});

  final Color color;
  final double alto;

  @override
  State<CursorParpadeante> createState() => _CursorParpadeanteState();
}

class _CursorParpadeanteState extends State<CursorParpadeante>
    with SingleTickerProviderStateMixin {
  late final AnimationController _control = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 550),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _control.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: CurvedAnimation(parent: _control, curve: Curves.easeInOut),
      child: Container(
        width: 3,
        height: widget.alto,
        margin: const EdgeInsets.only(left: 4),
        decoration: BoxDecoration(
          color: widget.color,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }
}
