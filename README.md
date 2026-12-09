# Laberinto

Juego móvil de laberintos hecho con Flutter: 21 niveles, corazones, cuadros rojos peligrosos y logros por desbloquear.

## Qué es

Laberinto es un juego en el que guías a un triángulo verde desde el inicio hasta la meta amarilla de cada mapa, sin quedarte sin corazones. Tiene seis pantallas: principal, juego, niveles, logros, ajustes y pausa.

## Por qué

Es un proyecto para llevar un prototipo diseñado en Figma a una aplicación funcional con Flutter, desde las pantallas hasta la lógica del juego.

## Cómo funciona

- **Movimiento:** desliza el dedo en cualquier dirección para mover al jugador una casilla. En escritorio o web también funcionan las flechas del teclado.
- **Corazones:** empiezas cada partida con 3. Cada cuadro rojo que pisas te quita uno; si llegas a 0, pierdes.
- **Meta:** al llegar al cuadro amarillo ganas el nivel y se desbloquea el siguiente.
- **Niveles:** son 21, y los mapas están dibujados con texto en `lib/niveles.dart`. Si un nivel no tiene mapa, se genera un laberinto automático.
- **Logros:** hay 6 y se marcan en verde al conseguirlos (por ejemplo, escapar por primera vez o terminar el nivel 8).
- **Ajustes:** incluye un interruptor de sonido, todavía sin audio.
- **Progreso:** se guarda solo mientras la app está abierta; al cerrarla se reinicia.

## Stack tecnológico

- **Lenguaje:** Dart
- **Framework:** Flutter (Material 3)
- **Dibujo del laberinto:** `CustomPaint`
- **Dependencias externas:** ninguna
- **Integración continua:** GitHub Actions (releases automáticas)

## Prerrequisitos

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (incluye Dart)
- Un emulador, un dispositivo físico o Chrome para ejecutar la app
- Git

Comprueba que todo esté listo con:

```bash
flutter doctor
```

## Cómo instalar

```bash
git clone https://github.com/TU_USUARIO/TU_REPO.git
cd TU_REPO
flutter pub get
flutter run
```

El logo vive en `assets/logo.png` y debe estar declarado en `pubspec.yaml`:

```yaml
flutter:
  uses-material-design: true
  assets:
    - assets/logo.png
```

## Cómo desarrollar

Estructura del proyecto:

```
lib/
├── main.dart      pantallas, lógica del juego y dibujo del laberinto
└── niveles.dart   mapas de los niveles
assets/
└── logo.png
```

Para crear o editar un nivel, modifica `lib/niveles.dart`. Cada mapa es una lista de líneas del mismo largo:

| Símbolo | Significado |
|---------|-------------|
| `#` | Muro |
| `.` | Camino |
| `S` | Inicio |
| `M` | Meta |
| `R` | Cuadro rojo (quita un corazón) |

Deja siempre muros en el borde, una sola `S`, una sola `M` y un camino que las conecte.

Comandos útiles durante el desarrollo:

```bash
flutter run            # ejecutar la app (usa r para hot reload)
flutter analyze        # revisar el código
```

## Releases automáticas

Cada push a la rama `main` ejecuta el workflow de `.github/workflows/release.yml`, que compila la app y crea una release nueva en GitHub con etiqueta `v1.0.N`, notas generadas automáticamente y estos binarios:

- `maze_app.apk` para Android
- `maze_app.ipa` para iOS (sin firmar)
