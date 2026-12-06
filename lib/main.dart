import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'niveles.dart';

void main() => runApp(const LaberintoApp());

// ---------------------------------------------------------------------------
// Progreso global (en memoria). Para guardarlo al cerrar la app puedes
// persistirlo en un JSON con path_provider, como en "Mi App".
// ---------------------------------------------------------------------------
class Progreso {
  static const int totalNiveles = 21;
  static int nivelDesbloqueado = 1;
  static final Set<int> logros = {}; // índices de la lista [textosLogros]
  static bool sonido = true;

  // Sirve para que Niveles y Logros se redibujen cuando cambia el progreso.
  static final ValueNotifier<int> version = ValueNotifier(0);
  static void notificar() => version.value++;
}

const List<String> textosLogros = [
  'Escapa por primera vez',
  'No pierdas ningún corazón en una partida',
  'Muere por primera vez',
  'Termina el nivel 2 sin perder ningún corazón',
  'Completa todos los niveles',
  'Escapa del nivel 8',
];

// ---------------------------------------------------------------------------
// App
// ---------------------------------------------------------------------------
class LaberintoApp extends StatelessWidget {
  const LaberintoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Laberinto',
      theme: ThemeData.dark(useMaterial3: true).copyWith(
        scaffoldBackgroundColor: Colors.black,
      ),
      home: const PantallaPrincipal(),
    );
  }
}

// ---------------------------------------------------------------------------
// Widgets reutilizables
// ---------------------------------------------------------------------------
const Color grisClaro = Color(0xFFD9D9D9);

class Boton extends StatelessWidget {
  final String texto;
  final VoidCallback? onTap;
  const Boton(this.texto, {super.key, this.onTap});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 220,
      height: 44,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: grisClaro,
          foregroundColor: Colors.black,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(2)),
        ),
        child: Text(texto, style: const TextStyle(fontSize: 16)),
      ),
    );
  }
}

/// Cuadro gris de relleno (en el prototipo es un espacio para imagen/contenido).
class CuadroGris extends StatelessWidget {
  final Widget? child;
  const CuadroGris({super.key, this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 260,
      height: 150,
      color: grisClaro,
      alignment: Alignment.center,
      child: child,
    );
  }
}

/// Encabezado con flecha de regreso y título centrado (Niveles y Logros).
class Encabezado extends StatelessWidget {
  final String titulo;
  const Encabezado(this.titulo, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          Text(titulo, style: const TextStyle(fontSize: 20)),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 1) Pantalla principal
// ---------------------------------------------------------------------------
class PantallaPrincipal extends StatelessWidget {
  const PantallaPrincipal({super.key});

  void _ir(BuildContext context, Widget pantalla) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => pantalla));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: IconButton(
                icon: const Icon(Icons.settings),
                onPressed: () => _ir(context, const PantallaAjustes()),
              ),
            ),
            Expanded(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Logo sin fondo gris
                    Image.asset('assets/logo.png', height: 150),
                    const SizedBox(height: 60),
                    Boton('Jugar',
                        onTap: () => _ir(context,
                            PantallaJuego(nivel: Progreso.nivelDesbloqueado))),
                    const SizedBox(height: 16),
                    Boton('Niveles',
                        onTap: () => _ir(context, const PantallaNiveles())),
                    const SizedBox(height: 16),
                    Boton('Logros',
                        onTap: () => _ir(context, const PantallaLogros())),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 3) Niveles
// ---------------------------------------------------------------------------
class PantallaNiveles extends StatelessWidget {
  const PantallaNiveles({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const Encabezado('Niveles'),
            Expanded(
              child: ValueListenableBuilder<int>(
                valueListenable: Progreso.version,
                builder: (_, __, ___) => GridView.builder(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 48, vertical: 12),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    mainAxisSpacing: 14,
                    crossAxisSpacing: 14,
                    childAspectRatio: 1.6,
                  ),
                  itemCount: Progreso.totalNiveles,
                  itemBuilder: (context, i) {
                    final n = i + 1;
                    final abierto = n <= Progreso.nivelDesbloqueado;
                    return ElevatedButton(
                      onPressed: abierto
                          ? () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => PantallaJuego(nivel: n)),
                              )
                          : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: grisClaro,
                        foregroundColor: Colors.black,
                        disabledBackgroundColor: const Color(0xFF4A4A4A),
                        disabledForegroundColor: Colors.white38,
                        padding: EdgeInsets.zero,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(2)),
                      ),
                      child: Text('$n'),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 4) Logros
// ---------------------------------------------------------------------------
class PantallaLogros extends StatelessWidget {
  const PantallaLogros({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const Encabezado('Logros'),
            Expanded(
              child: ValueListenableBuilder<int>(
                valueListenable: Progreso.version,
                builder: (_, __, ___) => ListView.separated(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 40, vertical: 12),
                  itemCount: textosLogros.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 14),
                  itemBuilder: (_, i) {
                    final logrado = Progreso.logros.contains(i);
                    return Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 14),
                      color: logrado ? const Color(0xFF3DDC57) : grisClaro,
                      alignment: Alignment.center,
                      child: Text(
                        textosLogros[i],
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.black),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 5) Ajustes
// ---------------------------------------------------------------------------
class PantallaAjustes extends StatefulWidget {
  const PantallaAjustes({super.key});

  @override
  State<PantallaAjustes> createState() => _PantallaAjustesState();
}

class _PantallaAjustesState extends State<PantallaAjustes> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Ajustes', style: TextStyle(fontSize: 20)),
              const SizedBox(height: 24),
              CuadroGris(
                child: SwitchListTile(
                  title: const Text('Sonido',
                      style: TextStyle(color: Colors.black)),
                  value: Progreso.sonido,
                  onChanged: (v) => setState(() => Progreso.sonido = v),
                ),
              ),
              const SizedBox(height: 24),
              Boton('Regresar', onTap: () => Navigator.pop(context)),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 6) Pausa
// ---------------------------------------------------------------------------
class PantallaPausa extends StatelessWidget {
  final int nivel;
  const PantallaPausa({super.key, required this.nivel});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Pausa', style: TextStyle(fontSize: 20)),
              const SizedBox(height: 24),
              CuadroGris(
                child: Text('Nivel $nivel',
                    style: const TextStyle(color: Colors.black, fontSize: 22)),
              ),
              const SizedBox(height: 24),
              Boton('Regresar', onTap: () => Navigator.pop(context)),
              const SizedBox(height: 16),
              Boton('Salir',
                  onTap: () =>
                      Navigator.popUntil(context, (ruta) => ruta.isFirst)),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Lógica del laberinto
// Direcciones: 0 = arriba, 1 = derecha, 2 = abajo, 3 = izquierda
// Cada celda guarda sus muros en un bitmask (bit d = hay muro en la dirección d)
// ---------------------------------------------------------------------------
const List<int> dxs = [0, 1, 0, -1];
const List<int> dys = [-1, 0, 1, 0];

class Laberinto {
  final int n;
  late final List<int> muros;

  Laberinto(this.n, int semilla) {
    muros = List.filled(n * n, 15);
    final azar = Random(semilla);
    final visitada = List.filled(n * n, false);
    final pila = <int>[0];
    visitada[0] = true;

    // Generación con búsqueda en profundidad (DFS)
    while (pila.isNotEmpty) {
      final c = pila.last;
      final x = c % n, y = c ~/ n;
      final opciones = <int>[];
      for (var d = 0; d < 4; d++) {
        final nx = x + dxs[d], ny = y + dys[d];
        if (nx < 0 || ny < 0 || nx >= n || ny >= n) continue;
        if (!visitada[ny * n + nx]) opciones.add(d);
      }
      if (opciones.isEmpty) {
        pila.removeLast();
        continue;
      }
      final d = opciones[azar.nextInt(opciones.length)];
      final vecina = (y + dys[d]) * n + (x + dxs[d]);
      muros[c] &= ~(1 << d);
      muros[vecina] &= ~(1 << ((d + 2) % 4));
      visitada[vecina] = true;
      pila.add(vecina);
    }
  }

  bool puedeIr(int x, int y, int d) => (muros[y * n + x] & (1 << d)) == 0;
}

/// Mapa de un nivel: cuadrícula de casillas (muro o camino) con inicio, meta
/// y cuadros rojos. Se crea desde un dibujo de texto o se genera automático.
class Mapa {
  final int filas, cols;
  final List<List<bool>> muro; // muro[y][x] == true -> hay muro
  final int inicioX, inicioY, metaX, metaY;
  final Set<int> trampas; // posiciones y * cols + x

  Mapa(this.filas, this.cols, this.muro, this.inicioX, this.inicioY,
      this.metaX, this.metaY, this.trampas);

  bool libre(int x, int y) =>
      x >= 0 && y >= 0 && x < cols && y < filas && !muro[y][x];

  /// Crea el mapa a partir de las líneas dibujadas a mano.
  factory Mapa.desdeTexto(List<String> lineas) {
    final filas = lineas.length;
    final cols = lineas.map((l) => l.length).reduce(max);
    final muro = List.generate(filas, (_) => List.filled(cols, false));
    final trampas = <int>{};
    var ix = 1, iy = 1, mx = cols - 2, my = filas - 2;

    for (var y = 0; y < filas; y++) {
      for (var x = 0; x < cols; x++) {
        // Si una línea es más corta, lo que falta cuenta como muro
        final c = x < lineas[y].length ? lineas[y][x] : '#';
        if (c == '#') {
          muro[y][x] = true;
        } else if (c == 'S') {
          ix = x;
          iy = y;
        } else if (c == 'M') {
          mx = x;
          my = y;
        } else if (c == 'R') {
          trampas.add(y * cols + x);
        }
      }
    }
    return Mapa(filas, cols, muro, ix, iy, mx, my, trampas);
  }

  /// Laberinto automático para los niveles que no tienen mapa dibujado.
  factory Mapa.generado(int nivel) {
    final n = 5 + (nivel - 1) ~/ 2; // más grande cada 2 niveles
    final lab = Laberinto(n, nivel * 7919);
    final g = 2 * n + 1;
    final muro = List.generate(g, (_) => List.filled(g, true));
    for (var cy = 0; cy < n; cy++) {
      for (var cx = 0; cx < n; cx++) {
        final tx = 2 * cx + 1, ty = 2 * cy + 1;
        muro[ty][tx] = false;
        for (var d = 0; d < 4; d++) {
          if (lab.puedeIr(cx, cy, d)) muro[ty + dys[d]][tx + dxs[d]] = false;
        }
      }
    }
    final azar = Random(nivel * 31 + 5);
    final cantidad = min(1 + nivel ~/ 3, 8);
    final trampas = <int>{};
    while (trampas.length < cantidad) {
      final cx = azar.nextInt(n), cy = azar.nextInt(n);
      if ((cx == 0 && cy == 0) || (cx == n - 1 && cy == n - 1)) continue;
      trampas.add((2 * cy + 1) * g + (2 * cx + 1));
    }
    return Mapa(g, g, muro, 2 * n - 1, 2 * n - 1, 1, 1, trampas);
  }
}

class MapaPainter extends CustomPainter {
  final Mapa mapa;
  final Set<int> trampas;
  final int px, py, dir;

  MapaPainter(this.mapa, this.trampas, this.px, this.py, this.dir);

  @override
  void paint(Canvas canvas, Size size) {
    final cs = size.width / mapa.cols;

    canvas.drawRect(Offset.zero & size, Paint()..color = Colors.white);

    // Muros
    final negro = Paint()..color = Colors.black;
    for (var y = 0; y < mapa.filas; y++) {
      for (var x = 0; x < mapa.cols; x++) {
        if (mapa.muro[y][x]) {
          canvas.drawRect(
              Rect.fromLTWH(x * cs, y * cs, cs + 0.5, cs + 0.5), negro);
        }
      }
    }

    // Meta
    canvas.drawRect(
      Rect.fromLTWH(mapa.metaX * cs + cs * 0.1, mapa.metaY * cs + cs * 0.1,
          cs * 0.8, cs * 0.8),
      Paint()..color = const Color(0xFFFFC107),
    );

    // Cuadros rojos (cada uno quita un corazón)
    final rojo = Paint()..color = Colors.red;
    for (final c in trampas) {
      final x = c % mapa.cols, y = c ~/ mapa.cols;
      canvas.drawRect(
        Rect.fromLTWH(x * cs + cs * 0.2, y * cs + cs * 0.2, cs * 0.6, cs * 0.6),
        rojo,
      );
    }

    // Jugador: triángulo verde que apunta hacia donde se movió
    final r = cs * 0.35;
    canvas.save();
    canvas.translate(px * cs + cs / 2, py * cs + cs / 2);
    canvas.rotate(dir * pi / 2);
    final tri = Path()
      ..moveTo(0, -r)
      ..lineTo(-r, r)
      ..lineTo(r, r)
      ..close();
    canvas.drawPath(tri, Paint()..color = const Color(0xFF2ECC40));
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant MapaPainter old) => true;
}

// ---------------------------------------------------------------------------
// 2) Juego
// Desliza el dedo (o usa las flechas del teclado) para moverte.
// Empiezas en la casilla S del mapa y la meta (cuadro amarillo) es la casilla M.
// ---------------------------------------------------------------------------
class PantallaJuego extends StatefulWidget {
  final int nivel;
  const PantallaJuego({super.key, required this.nivel});

  @override
  State<PantallaJuego> createState() => _PantallaJuegoState();
}

class _PantallaJuegoState extends State<PantallaJuego> {
  late Mapa mapa;
  late Set<int> trampas;
  int vidas = 3;
  int px = 0, py = 0, dir = 0;
  bool terminado = false;
  Offset _acum = Offset.zero;

  @override
  void initState() {
    super.initState();
    _iniciar();
  }

  void _iniciar() {
    final nivel = widget.nivel;
    final lineas = mapasNiveles[nivel];
    mapa = lineas != null ? Mapa.desdeTexto(lineas) : Mapa.generado(nivel);
    trampas = {...mapa.trampas}; // copia: se van quitando al pisarlas
    px = mapa.inicioX;
    py = mapa.inicioY;
    dir = 0;
    vidas = 3;
    terminado = false;
  }

  void _mover(int d) {
    if (terminado) return;
    final nx = px + dxs[d], ny = py + dys[d];
    if (!mapa.libre(nx, ny)) return;
    setState(() {
      px = nx;
      py = ny;
      dir = d;
      if (trampas.remove(py * mapa.cols + px)) vidas--;
    });
    if (vidas <= 0) {
      _morir();
    } else if (px == mapa.metaX && py == mapa.metaY) {
      _ganar();
    }
  }

  void _ganar() {
    terminado = true;
    final nivel = widget.nivel;
    Progreso.logros.add(0);
    if (vidas == 3) Progreso.logros.add(1);
    if (nivel == 2 && vidas == 3) Progreso.logros.add(3);
    if (nivel == 8) Progreso.logros.add(5);
    if (nivel == Progreso.totalNiveles) Progreso.logros.add(4);
    if (nivel < Progreso.totalNiveles &&
        nivel + 1 > Progreso.nivelDesbloqueado) {
      Progreso.nivelDesbloqueado = nivel + 1;
    }
    Progreso.notificar();

    _dialogo(
      titulo: '¡Escapaste!',
      acciones: [
        if (nivel < Progreso.totalNiveles)
          _accion('Siguiente nivel', () {
            Navigator.of(context).pushReplacement(MaterialPageRoute(
                builder: (_) => PantallaJuego(nivel: nivel + 1)));
          }),
        _accion('Menú', () => Navigator.of(context).pop()),
      ],
    );
  }

  void _morir() {
    terminado = true;
    Progreso.logros.add(2);
    Progreso.notificar();
    _dialogo(
      titulo: 'Te quedaste sin corazones',
      acciones: [
        _accion('Reintentar', () => setState(_iniciar)),
        _accion('Menú', () => Navigator.of(context).pop()),
      ],
    );
  }

  /// Botón del diálogo: primero cierra el diálogo y luego ejecuta la acción.
  Widget _accion(String texto, VoidCallback alPulsar) {
    return Builder(
      builder: (dctx) => TextButton(
        onPressed: () {
          Navigator.of(dctx).pop();
          alPulsar();
        },
        child: Text(texto),
      ),
    );
  }

  void _dialogo({required String titulo, required List<Widget> acciones}) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: Text(titulo),
        actions: acciones,
      ),
    );
  }

  KeyEventResult _teclado(FocusNode nodo, KeyEvent e) {
    if (e is! KeyDownEvent) return KeyEventResult.ignored;
    final mapa = {
      LogicalKeyboardKey.arrowUp: 0,
      LogicalKeyboardKey.arrowRight: 1,
      LogicalKeyboardKey.arrowDown: 2,
      LogicalKeyboardKey.arrowLeft: 3,
    };
    final d = mapa[e.logicalKey];
    if (d == null) return KeyEventResult.ignored;
    _mover(d);
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Focus(
          autofocus: true,
          onKeyEvent: _teclado,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    for (var i = 0; i < 3; i++)
                      Icon(
                        i < vidas ? Icons.favorite : Icons.favorite_border,
                        color: Colors.red,
                      ),
                    const Spacer(),
                    Text('Nivel ${widget.nivel}'),
                    IconButton(
                      icon: const Icon(Icons.pause),
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) =>
                                PantallaPausa(nivel: widget.nivel)),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onPanStart: (_) => _acum = Offset.zero,
                  onPanUpdate: (d) {
                    _acum += d.delta;
                    if (_acum.distance > 16) {
                      final dir = _acum.dx.abs() > _acum.dy.abs()
                          ? (_acum.dx > 0 ? 1 : 3)
                          : (_acum.dy > 0 ? 2 : 0);
                      _mover(dir);
                      _acum = Offset.zero;
                    }
                  },
                  child: Column(
                    children: [
                      const SizedBox(height: 24),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: AspectRatio(
                          aspectRatio: mapa.cols / mapa.filas,
                          child: CustomPaint(
                            painter: MapaPainter(mapa, trampas, px, py, dir),
                          ),
                        ),
                      ),
                      const Spacer(),
                      const Padding(
                        padding: EdgeInsets.only(bottom: 24),
                        child: Text('Desliza para moverte',
                            style: TextStyle(color: Colors.white54)),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}