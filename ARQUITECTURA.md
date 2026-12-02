# Arquitectura de la Calculadora: layouts y componentes

> Versión con **calculadora científica** y código separado en componentes (2 de diciembre de 2026).
> Los números de línea corresponden a esa fecha; si los archivos cambian, pueden moverse.

## Índice

1. [Resumen](#1-resumen)
2. [Estructura de archivos](#2-estructura-de-archivos)
3. [¿Qué es un layout?](#3-qué-es-un-layout)
4. [Layouts que usa la app](#4-layouts-que-usa-la-app) + 2 ejemplos
5. [Componentes: con estado y sin estado](#5-componentes-con-estado-y-sin-estado) + 2 ejemplos
6. [Cómo fluye el estado](#6-cómo-fluye-el-estado)
7. [La lógica: evaluador de expresiones](#7-la-lógica-evaluador-de-expresiones)
8. [Pruebas](#8-pruebas)

---

## 1. Resumen

| Pregunta | Respuesta |
|---|---|
| ¿Usa layouts? | **Sí**: de estructura, de un hijo, de varios hijos y adaptables. |
| ¿Usa componentes propios? | **Sí, 11 clases**: 5 **con estado** y 6 **sin estado**. |
| ¿Dónde vive el estado principal? | En `PantallaCalculadora` (con estado), que lo pasa a los demás por parámetros. |
| ¿Dónde están las reglas de la calculadora? | En `lib/logica/`, en Dart puro (sin widgets). |
| ¿Funciona? | Sí. `flutter analyze` sin problemas y **39 pruebas** pasan. |

---

## 2. Estructura de archivos

```
lib/
├─ main.dart                        ← main(), crearCalculadora(), CalculadoraApp
├─ tema.dart                        ← colores claro/oscuro y sombras neumórficas
├─ logica/                          ← Dart puro: sin widgets, fácil de probar
│  ├─ formato.dart                  ← 1.234,5 · 1,5E21
│  ├─ evaluador.dart                ← paréntesis, precedencia, funciones, errores
│  └─ calculadora.dart              ← qué pasa al presionar cada tecla
└─ widgets/                         ← componentes visuales
   ├─ pantalla_calculadora.dart     ← CON estado: une todo
   ├─ visor.dart                    ← sin estado: operación y resultado
   ├─ panel_cientifico.dart         ← sin estado: desplegable sin/cos/ln…
   ├─ teclado.dart                  ← sin estado: teclado principal
   ├─ boton_neumorfico.dart         ← CON estado: botón con relieve
   ├─ barra_superior.dart           ← sin estado: botón historial + interruptor de tema
   ├─ panel_historial.dart          ← CON estado: lista de operaciones
   └─ cursor_parpadeante.dart       ← CON estado: cursor animado
```

| Archivo | Líneas | Propósito |
|---|---|---|
| `lib/main.dart` | 40 | Arranca la app |
| `lib/tema.dart` | 86 | Paleta de colores |
| `lib/logica/formato.dart` | 53 | Formato de números |
| `lib/logica/evaluador.dart` | 271 | Calcula expresiones |
| `lib/logica/calculadora.dart` | 316 | Reglas de las teclas |
| `lib/widgets/*.dart` (8 archivos) | ~1330 | Interfaz |

---

## 3. ¿Qué es un layout?

Un **layout** es un widget cuyo trabajo es **acomodar a otros widgets**: decide **dónde** va cada
hijo y **qué tamaño** tiene. No dibuja nada visible por sí mismo.

```
  Las restricciones bajan  ⬇   "Puedes medir entre 0 y 375 px de ancho"
  Los tamaños suben        ⬆   "Yo mido 77 × 77"
  El padre posiciona       📍  "Entonces te pongo en x=19, y=350"
```

| Tipo | Para qué sirve | Ejemplos |
|---|---|---|
| **Estructura de pantalla** | El "esqueleto" de la app | `MaterialApp`, `Scaffold`, `SafeArea` |
| **Un solo hijo** | Centrar, alinear, márgenes, limitar o escalar | `Center`, `Align`, `Padding`, `ConstrainedBox`, `FittedBox`, `SizedBox` |
| **Varios hijos** | Fila, columna, capas o lista | `Row`, `Column`, `Stack`, `ListView`, `Expanded`, `Flexible`, `Spacer` |
| **Adaptable** | Cambiar según el espacio disponible | `LayoutBuilder`, `AnimatedSize`, `MediaQuery` |

---

## 4. Layouts que usa la app

| Tipo | Widget | Archivo | Para qué |
|---|---|---|---|
| Estructura | `MaterialApp` | `lib/main.dart` | Raíz: título, fuente Poppins + respaldo matemático |
| Estructura | `Scaffold`, `SafeArea`, `AnnotatedRegion` | `lib/widgets/pantalla_calculadora.dart` | Pantalla, muesca y barra de estado |
| Un hijo | `Center` + `ConstrainedBox` | `lib/widgets/pantalla_calculadora.dart` | Ancho máximo de 420 px (tablet/web) |
| Un hijo | `Padding` | `lib/widgets/pantalla_calculadora.dart` | Márgenes de 19 px (como en Figma) |
| Un hijo | `Align` + `FittedBox` | `lib/widgets/visor.dart` | Resultado abajo a la derecha; se achica si no cabe |
| Un hijo | `Positioned` | `lib/widgets/visor.dart` | Indicador DEG/RAD/INV arriba a la izquierda |
| Varios hijos | `Column` | `pantalla_calculadora.dart`, `teclado.dart`, `panel_cientifico.dart`, `visor.dart` | Apilar barra, visor, panel y teclado |
| Varios hijos | `Row` | `teclado.dart`, `panel_cientifico.dart`, `barra_superior.dart` | Filas de botones |
| Varios hijos | `Stack` | `lib/widgets/visor.dart` | Indicador + contenido; animación del resultado |
| Varios hijos | `Expanded` | `lib/widgets/pantalla_calculadora.dart` | El visor ocupa el espacio sobrante |
| Varios hijos | `ListView.separated` + `Flexible` | `lib/widgets/panel_historial.dart` | Lista del historial |
| Adaptable | `LayoutBuilder` | `lib/widgets/pantalla_calculadora.dart` | Tamaño de los botones según la pantalla |
| Adaptable | `AnimatedSize` + `ClipRect` | `lib/widgets/panel_cientifico.dart` | Desplegar el panel científico |

### Árbol de la pantalla

```
Scaffold                                     (pantalla_calculadora.dart)
└─ SafeArea → Center → ConstrainedBox (máx. 420 px)
   └─ LayoutBuilder  ← calcula el alto de los botones
      └─ Padding (19 px)
         └─ Column
            ├─ Row ─────────── [🕘 historial]  ←spaceBetween→  [☀/🌙 tema]   (barra_superior.dart)
            ├─ Expanded
            │   └─ Visor ────── Stack                                        (visor.dart)
            │        ├─ Positioned: "DEG  INV"
            │        └─ Align → FittedBox → AnimatedSwitcher
            │             └─ Column: "sin(30) + 2^3" / "= 8,5"
            ├─ PanelCientifico ─ Column                                      (panel_cientifico.dart)
            │   ├─ Row: [√] [π] [xʸ] [x!] (⌄)       ← siempre visible
            │   └─ ClipRect → AnimatedSize           ← se despliega
            │        ├─ Row: [DEG] [sin] [cos] [tan]
            │        ├─ Row: [INV] [e]   [ln]  [log]
            │        └─ Row: [1/x] [|x|] [∛]   [±]
            └─ Teclado ──────── Column de 5 Row                              (teclado.dart)
                 ├─ [C] [( )] [%] [÷]
                 ├─ [7] [8]  [9] [×]
                 ├─ [4] [5]  [6] [−]
                 ├─ [1] [2]  [3] [+]
                 └─ [   0   ] [.] [=]
```

### Ejemplo de layout 1: el teclado (`Column` + `Row` + `SizedBox`)

📄 **Archivo:** `lib/widgets/teclado.dart`, [líneas 51–80](lib/widgets/teclado.dart#L51)
🧩 **Tipo:** layout de **varios hijos**

```dart
return Column(                                   // apila las 5 filas
  children: [
    for (final (i, fila) in filas.indexed) ...[
      if (i > 0) SizedBox(height: espacio),      // 10 px entre filas
      Row(                                       // una fila de botones
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          for (final tecla in fila)
            BotonNeumorfico(
              alto: altoBoton,
              // El "0" ocupa dos columnas.
              ancho: tecla == '0' ? anchoBoton * 2 + espacio : anchoBoton,
              ...
```

| Widget | Trabajo |
|---|---|
| `Column` | Apila las 5 filas **una debajo de otra**. |
| `Row` | Pone los botones de cada fila **uno al lado del otro**. |
| `spaceBetween` | Reparte el espacio sobrante **entre** los botones. |
| `SizedBox(height: 10)` | Espacio vacío de 10 px entre filas, como en Figma. |

> **¿Por qué `Row` y no `GridView`?** El `0` ocupa dos columnas: con filas basta con darle
> el doble de ancho; con una cuadrícula habría que hacer trucos.

### Ejemplo de layout 2: tamaño adaptable (`LayoutBuilder`) + panel desplegable

📄 **Archivo:** `lib/widgets/pantalla_calculadora.dart`, [líneas 161–177](lib/widgets/pantalla_calculadora.dart#L161)
🧩 **Tipo:** layout **adaptable**

```dart
LayoutBuilder(builder: (context, medidas) => _contenido(tema, medidas))
...
Widget _contenido(Tema tema, BoxConstraints medidas) {
  final altoPanel = (medidas.maxHeight * 0.055).clamp(30.0, 42.0);
  final filasPanel = _panelAbierto ? 4 : 1;               // ← ¿panel abierto?
  final altoZonaPanel = filasPanel * altoPanel + (filasPanel - 1) * espacio;
  final porAncho = (ancho - espacio * 3) / 4;             // 4 columnas
  final porAlto = (medidas.maxHeight * 0.68 - altoZonaPanel - ...) / 5;  // 5 filas
  final altoBoton = math.max(math.min(porAncho, porAlto), 36.0);
```

`LayoutBuilder` pregunta **cuánto espacio hay** (`medidas`) y calcula el tamaño de los botones.
Si el panel científico está abierto, le **quita alto** al teclado: los botones conservan el
ancho y solo se achatan, como en Android.

| Pantalla iPhone 11 Pro (375 × 812) | Ancho del botón | Alto del botón |
|---|---|---|
| Panel cerrado | 76,8 px | **76,8 px** (cuadrado, como en Figma) |
| Panel abierto | 76,8 px | **≈ 54 px** (rectángulo) |

El panel se despliega con `AnimatedSize` ([`lib/widgets/panel_cientifico.dart` línea 129](lib/widgets/panel_cientifico.dart#L129)):
anima su propio alto de 0 a 3 filas, y `ClipRect` recorta lo que sobresale durante la animación.

---

## 5. Componentes: con estado y sin estado

| | **Sin estado** (`StatelessWidget`) | **Con estado** (`StatefulWidget`) |
|---|---|---|
| ¿Qué muestra? | Solo lo que recibe por parámetros | Parámetros + **su propia memoria** |
| ¿Cambia solo? | No; cambia si el padre le pasa otros datos | Sí, con `setState()` |
| ¿Ciclo de vida? | No | Sí: `initState()`, `dispose()`… |
| Úsalo cuando… | Solo "dibuja" datos | Recuerda algo, anima o maneja controladores |

### Los 11 componentes de la app

| Componente | Tipo | Archivo | ¿Por qué ese tipo? |
|---|---|---|---|
| `CalculadoraApp` | Sin estado | `lib/main.dart` | Solo configura `MaterialApp` y la fuente. |
| `PantallaCalculadora` | **Con estado** | `lib/widgets/pantalla_calculadora.dart` | Dueña de todo lo que cambia: la calculadora, el tema, el historial y el panel abierto/cerrado. |
| `Visor` | Sin estado | `lib/widgets/visor.dart` | Recibe textos ya calculados; avisa de los gestos con *callbacks*. |
| `PanelCientifico` | Sin estado | `lib/widgets/panel_cientifico.dart` | Abierto/cerrado, INV y DEG llegan por parámetros; el padre lo cierra al usar una función. |
| `Teclado` | Sin estado | `lib/widgets/teclado.dart` | Solo acomoda botones y reenvía los toques. |
| `BotonNeumorfico` | **Con estado** | `lib/widgets/boton_neumorfico.dart` | Recuerda si el dedo lo está **presionando**; al tocarlo solo se redibuja él. |
| `BotonRedondo` | Sin estado | `lib/widgets/barra_superior.dart` | Icono y acción por parámetro. |
| `InterruptorTema` | Sin estado | `lib/widgets/barra_superior.dart` | Recibe `modoOscuro` y avisa al tocarlo. |
| `PanelHistorial` | **Con estado** | `lib/widgets/panel_historial.dart` | La lista se vacía con "Borrar" mientras está abierto. |
| `FilaHistorial` | Sin estado | `lib/widgets/panel_historial.dart` | Muestra una operación. |
| `CursorParpadeante` | **Con estado** | `lib/widgets/cursor_parpadeante.dart` | Guarda y libera un `AnimationController`. |

### Ejemplo de componente 1: `BotonNeumorfico` (**con estado**)

📄 **Archivo:** `lib/widgets/boton_neumorfico.dart`
- **Definición:** [línea 13](lib/widgets/boton_neumorfico.dart#L13) (widget) y [línea 53](lib/widgets/boton_neumorfico.dart#L53) (estado)
- **Uso:** en `lib/widgets/teclado.dart` (19 botones) y `lib/widgets/panel_cientifico.dart` (16 botones)

```dart
class BotonNeumorfico extends StatefulWidget {      // 1) configuración que llega del padre
  final String etiqueta;          // "7", "sin", "x"
  final String? superindice;      // "y" → se dibuja xʸ
  final bool activo;              // operador pendiente / INV encendido
  final VoidCallback alPresionar; // qué hacer al tocarlo (lo decide el padre)
  ...
}

class _BotonNeumorficoState extends State<BotonNeumorfico> {
  bool _presionado = false;       // 2) MEMORIA PROPIA del botón

  void _cambiarPresionado(bool valor) {
    if (_presionado != valor) setState(() => _presionado = valor);
  }
  ...
  onTapDown: (_) { HapticFeedback.lightImpact(); _cambiarPresionado(true); },  // se hunde
  onTapUp:   (_) { _cambiarPresionado(false); widget.alPresionar(); },          // se suelta
```

**¿Por qué con estado?**
```
ANTES (StatefulBuilder)                    AHORA (BotonNeumorfico con estado)
tocas [7] → se redibujaba TODO:            tocas [7] → setState del botón:
  19 botones + visor + barra                 solo [7] se hunde
```
El dato "estoy presionado" **solo le importa al botón**, así que vive en el botón. Lo que sí le
importa a toda la pantalla (qué tecla se presionó) se avisa al padre con `alPresionar`.

### Ejemplo de componente 2: `PanelCientifico` (**sin estado**)

📄 **Archivo:** `lib/widgets/panel_cientifico.dart`
- **Definición:** [línea 15](lib/widgets/panel_cientifico.dart#L15)
- **Uso:** `lib/widgets/pantalla_calculadora.dart`, [línea 222](lib/widgets/pantalla_calculadora.dart#L222)

```dart
// Uso en la pantalla (el padre CON estado decide todo):
PanelCientifico(
  abierto: _panelAbierto,            // ← dato del padre
  inverso: _logica.inverso,          // ← dato del padre
  grados: _logica.grados,            // ← dato del padre
  alTecla: _presionar,               // → avisa qué función se tocó
  alAlternar: () => setState(() => _panelAbierto = !_panelAbierto),  // → abrir/cerrar
)

// Dentro del panel: solo "dibuja" según lo que recibe.
inverso ? boton('sin¯¹') : boton('sin'),
inverso ? boton('eˣ', etiqueta: 'e', superindice: 'x') : boton('ln'),
```

**¿Por qué sin estado, si se abre y se cierra?** Porque **otro** componente necesita saber si está
abierto:

| Quién lo necesita | Para qué |
|---|---|
| `PantallaCalculadora` | Achicar el teclado cuando el panel está abierto |
| `PantallaCalculadora` | Cerrarlo solo al usar una función (como Android) |

Si el panel guardara `abierto` por su cuenta, la pantalla no se enteraría. Por eso el dato
**sube** al padre ("elevar el estado") y el panel queda sin estado.

---

## 6. Cómo fluye el estado

```
                 ┌───────────────── PantallaCalculadora (CON estado) ─────────────────┐
                 │  _logica (LogicaCalculadora) · _modoOscuro · _historial · _panelAbierto │
                 └───────┬───────────────┬──────────────────┬──────────────────┬───────┘
          datos ↓        │               │                  │                  │
                         ▼               ▼                  ▼                  ▼
                       Visor      PanelCientifico        Teclado        BarraSuperior
                   (sin estado)    (sin estado)       (sin estado)      (sin estado)
                         │               │                  │
          avisos ↑       └──── alTecla("sin") / alTecla("7") / alBorrar() ────┐
                                                                               ▼
                                                     setState(() => _logica.presionar(tecla))
                                                                               │
                                                     se redibuja con los datos nuevos ◄┘
```

**Regla:** los datos **bajan** por parámetros; los eventos **suben** por *callbacks*.

---

## 7. La lógica: evaluador de expresiones

La expresión se guarda como una lista de piezas (*tokens*) y se calcula con un
**analizador recursivo** (`lib/logica/evaluador.dart`):

```
"sin(30) + 2^3"  →  ['sin(', '30', ')', '+', '2', '^', '3']  →  0,5 + 8  =  8,5
```

### Precedencia (de mayor a menor)

| Nivel | Operación | Ejemplo |
|---|---|---|
| 1 | Paréntesis y funciones | `(2+3)`, `sin(30)`, `√(9)` |
| 2 | Postfijos | `5!`, `50%`, `3²`, `4¯¹` |
| 3 | Potencia (de derecha a izquierda) | `2^3^2 = 2^9 = 512` |
| 4 | Signo negativo | `-2^2 = -4` (como Android) |
| 5 | × ÷ y multiplicación implícita | `2π`, `3(1+2)` |
| 6 | + − | |

### Errores e indeterminaciones (muestran "Error" + el motivo)

| Caso | Mensaje |
|---|---|
| `9 ÷ 0`, `0 ÷ 0`, `0¯¹`, `0^-1` | No se puede dividir entre 0 |
| `0^0` | 0⁰ es una indeterminación |
| `√(-4)` | No existe la raíz de un número negativo |
| `ln(0)`, `log(-1)` | El logaritmo solo existe para números > 0 |
| `sin¯¹(2)` | sin¯¹ solo acepta valores entre -1 y 1 |
| `tan(90°)` | La tangente no existe en ese ángulo |
| `(-3)!`, `2,5!` | El factorial solo acepta enteros ≥ 0 |
| `(-8)^0,5` | El resultado no es un número real |
| `171!`, `10^400` | Número demasiado grande |

---

## 8. Pruebas

| Archivo | Pruebas | Qué cubre |
|---|---|---|
| `test/logica_test.dart` | 27 | Precedencia, paréntesis, negativos, todas las funciones, errores, formato (sin abrir la interfaz) |
| `test/widget_test.dart` | 12 | Interfaz completa: teclado, panel, INV/DEG, historial, tema, gestos |

```bash
flutter test          # 39 pruebas
flutter analyze       # sin problemas
```
