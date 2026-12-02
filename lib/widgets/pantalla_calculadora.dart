import 'dart:math' as math;
import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../logica/calculadora.dart';
import '../logica/formato.dart';
import '../tema.dart';
import 'barra_superior.dart';
import 'panel_cientifico.dart';
import 'panel_historial.dart';
import 'teclado.dart';
import 'visor.dart';

/// Pantalla principal: une la logica con los componentes visuales.
///
/// CON ESTADO: es la dueña de todo lo que cambia (la calculadora, el tema,
/// el historial, si el panel cientifico esta abierto…) y se lo pasa a los
/// componentes sin estado por parametros.
class PantallaCalculadora extends StatefulWidget {
  const PantallaCalculadora({super.key, required this.preferencias});

  final SharedPreferences preferencias;

  @override
  State<PantallaCalculadora> createState() => _PantallaCalculadoraState();
}

class _PantallaCalculadoraState extends State<PantallaCalculadora> {
  static const _maximoHistorial = 50;

  late final LogicaCalculadora _logica;
  late final List<String> _historial;
  late bool _modoOscuro;
  bool _panelAbierto = false;
  int _contadorErrores = 0;

  SharedPreferences get _preferencias => widget.preferencias;

  @override
  void initState() {
    super.initState();
    _logica = LogicaCalculadora(
      grados: _preferencias.getBool('grados') ?? true,
    );
    _historial = _preferencias.getStringList('historial') ?? <String>[];
    // Tema: el que eligio el usuario o, si nunca eligio, el del sistema.
    _modoOscuro =
        _preferencias.getBool('modoOscuro') ??
        PlatformDispatcher.instance.platformBrightness == Brightness.dark;
  }

  void _presionar(String tecla) {
    setState(() {
      final habiaError = _logica.hayError;
      final entrada = _logica.presionar(tecla);

      if (entrada != null) {
        _historial.add(entrada);
        if (_historial.length > _maximoHistorial) _historial.removeAt(0);
        _preferencias.setStringList('historial', _historial);
      }
      if (_logica.hayError && !habiaError) {
        _contadorErrores++; // sacude la pantalla
        HapticFeedback.heavyImpact();
      }
      if (tecla == 'DEG/RAD') {
        _preferencias.setBool('grados', _logica.grados);
      }
      // Como en Android: el panel se cierra al usar una funcion.
      if (_panelAbierto && tecla != 'INV' && tecla != 'DEG/RAD') {
        _panelAbierto = false;
      }
    });
  }

  void _borrar() {
    HapticFeedback.selectionClick();
    setState(_logica.borrar);
  }

  void _cambiarTema() {
    setState(() => _modoOscuro = !_modoOscuro);
    _preferencias.setBool('modoOscuro', _modoOscuro);
  }

  void _abrirHistorial(Tema tema) {
    mostrarHistorial(
      context,
      tema: tema,
      historial: _historial,
      alBorrarTodo: () {
        setState(_historial.clear);
        _preferencias.remove('historial');
      },
      alElegir: (expresion, resultado) =>
          setState(() => _logica.cargarResultado(expresion, resultado)),
    );
  }

  void _copiar(Tema tema) {
    final texto = _logica.textoParaCopiar;
    if (texto == null) return;
    HapticFeedback.mediumImpact();
    Clipboard.setData(ClipboardData(text: formatear(texto)));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            'Copiado ✓  ${formatear(texto)}',
            style: TextStyle(color: tema.textoResultado),
          ),
          backgroundColor: Color.lerp(tema.numero[0], tema.fondo, 0.3),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final tema = _modoOscuro ? temaOscuro : temaClaro;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      // Barra de estado y de navegacion del color del tema.
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: tema.iconosBarra,
        statusBarBrightness: _modoOscuro ? Brightness.dark : Brightness.light,
        systemNavigationBarColor: tema.fondo,
        systemNavigationBarIconBrightness: tema.iconosBarra,
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: AnimatedContainer(
          // Transicion suave del color de fondo al cambiar de tema.
          key: const Key('fondo'),
          duration: duracionAnimacion,
          color: tema.fondo,
          child: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: LayoutBuilder(
                  builder: (context, medidas) => _contenido(tema, medidas),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _contenido(Tema tema, BoxConstraints medidas) {
    // Medidas adaptables: en el diseño los botones son de 77 px con 10 px
    // de separacion. El panel cientifico le quita alto al teclado.
    const margen = 19.0;
    const espacio = 10.0;
    final ancho = medidas.maxWidth - margen * 2;
    final altoPanel = (medidas.maxHeight * 0.055).clamp(30.0, 42.0);
    final filasPanel = _panelAbierto ? 4 : 1;
    final altoZonaPanel = filasPanel * altoPanel + (filasPanel - 1) * espacio;
    final porAncho = (ancho - espacio * 3) / 4;
    final porAlto =
        (medidas.maxHeight * 0.68 -
            altoZonaPanel -
            espacio * 1.5 -
            espacio * 4) /
        5;
    final altoBoton = math.max(math.min(porAncho, porAlto), 36.0);

    return Padding(
      padding: const EdgeInsets.fromLTRB(margen, 12, margen, margen),
      child: Column(
        children: [
          // Barra superior: historial y tema.
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              BotonRedondo(
                key: const Key('abrir_historial'),
                tema: tema,
                icono: Icons.history_rounded,
                descripcion: 'Historial',
                alTocar: () => _abrirHistorial(tema),
              ),
              InterruptorTema(
                key: const Key('cambiar_tema'),
                tema: tema,
                modoOscuro: _modoOscuro,
                alCambiar: _cambiarTema,
              ),
            ],
          ),
          Expanded(
            child: Visor(
              tema: tema,
              expresion: formatearExpresion(_logica.expresion),
              principal: _logica.hayError
                  ? _logica.principal
                  : formatear(_logica.principal),
              mensajeError: _logica.mensajeError,
              hayResultado: _logica.hayResultado,
              hayError: _logica.hayError,
              grados: _logica.grados,
              inverso: _logica.inverso,
              versionResultado: _logica.versionResultado,
              contadorErrores: _contadorErrores,
              alDeslizarLado: _borrar,
              alDeslizarAbajo: () => _abrirHistorial(tema),
              alMantener: () => _copiar(tema),
            ),
          ),
          const SizedBox(height: espacio * 1.5),
          PanelCientifico(
            tema: tema,
            abierto: _panelAbierto,
            inverso: _logica.inverso,
            grados: _logica.grados,
            ancho: ancho,
            alto: altoPanel,
            espacio: espacio,
            alTecla: _presionar,
            alAlternar: () => setState(() => _panelAbierto = !_panelAbierto),
          ),
          const SizedBox(height: espacio * 1.5),
          Teclado(
            tema: tema,
            anchoBoton: porAncho,
            altoBoton: altoBoton,
            espacio: espacio,
            operadorActivo: _logica.operadorPendiente,
            alTecla: _presionar,
            alBorrar: _borrar,
          ),
        ],
      ),
    );
  }
}
