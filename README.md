# vrlizate_spatial_audio

![Arquitectura de vrlizate_spatial_audio](doc/overview.png)

Motor de audio espacial 3D en **Pure Dart** para el **VRlizate SDK** (`v1.0.0`): atenuación por distancia y paneo estéreo siguiendo el giro de cabeza, zonas acústicas ambientales, mezclador priorizado multi-emisor, política de voz por proximidad y sintetizador procedural de efectos *foley* en WAV sin assets externos.

> Depende únicamente de `vector_math` y `vrlizate_world` (`VrWorldAddress`). Importarlo no inicializa micrófono, WebRTC, reproductores nativos ni Firebase. Consulta [CHANGELOG.md](CHANGELOG.md).

---

## ¿Qué resuelve y cuándo usarlo?

- **Audio posicional inmediato en audífonos estéreo:** calcula ganancia y balance L/R (`-1.0` izquierda a `+1.0` derecha) a partir de la posición 3D de la fuente y el giro (`yaw`) del oyente.
- **Zonas con identidad sonora propia:** cambia automáticamente reverb y filtro pasa-bajos al entrar en `concertHall`, `smallRoom`, `corridor`, `underwater`, `cyberArena` u `openAir`.
- **Chat de voz por proximidad seguro:** `VrProximityAudioPolicy` garantiza que dos usuarios en instancias distintas, silenciados, bloqueados o sin consentimiento explícito siempre reciban `(0.0, 0.0)`.
- **Efectos UI/VR sin pesar megabytes:** genera clics, pasos, *whoosh*, campanas o latidos al vuelo con `VrProceduralSfx` y expórtalos como WAV PCM 16-bit listos para reproducir.

---

## Instalación

```yaml
dependencies:
  vrlizate_spatial_audio: ^1.0.0
  vector_math: ^2.1.4
```

---

## Ejemplos de implementación

Ejecuta los tres escenarios reales desde [example/vrlizate_spatial_audio_example.dart](example/vrlizate_spatial_audio_example.dart).

### 1. Evaluar ganancia y paneo estéreo al girar la cabeza

```dart
import 'package:vector_math/vector_math.dart' as vm;
import 'package:vrlizate_spatial_audio/vrlizate_spatial_audio.dart';

final (gain, pan) = VrSpatialAudioEvaluator.evaluate(
  source: vm.Vector3(4.0, 1.6, -2.0),
  listener: vm.Vector3(0.0, 1.6, 0.0),
  listenerYaw: 0.0, // +Y arriba, -Z al frente
);
```

### 2. Mezclador multi-emisor con zona acústica y límite de voces

```dart
final club = VrWorldAddress(worldId: 'vrlizate.club', instanceId: 'main');
final mixer = VrAudioSceneMixer(maxActiveEmitters: 8)
  ..addZone(
    VrAcousticZone.fromEnvironment(
      id: 'zone.hall',
      world: club,
      center: vm.Vector3.zero(),
      radiusMeters: 30,
      environment: VrAcousticEnvironment.concertHall,
    ),
  );

final mixes = mixer.evaluateScene(
  listenerWorld: club,
  listenerPosition: vm.Vector3(0, 1.6, 0),
  listenerYaw: 0,
  emitters: [
    VrSpatialAudioEmitter(
      id: 'dj-stage',
      world: club,
      position: vm.Vector3(4, 1.6, -6),
      priority: 10,
    ),
  ],
);
```

### 3. Política de proximidad con consentimiento + foley WAV procedural

```dart
final policy = VrProximityAudioPolicy();
final (voiceGain, voicePan) = policy.evaluate(
  sourceSpace: club,
  listenerSpace: club,
  source: vm.Vector3(-2.5, 1.6, -1.0),
  listener: vm.Vector3(0, 1.6, 0),
  listenerYaw: 0,
  sourceOptedIn: true,
  listenerOptedIn: true,
);

final mono = VrProceduralSfx.click(sampleRate: 16000, volume: 0.8);
final stereo = VrProceduralSfx.spatializeStereo(
  mono: mono,
  source: vm.Vector3(3, 1.6, -1),
  listener: vm.Vector3(0, 1.6, 0),
  listenerYaw: 0,
);
final wavBytes = VrProceduralSfx.encodeWavPcm16(stereo, sampleRate: 16000, channels: 2);
```

---

## API principal

| Clase | Función principal |
| --- | --- |
| `VrSpatialAudioEvaluator` | Curva inversa de distancia + paneo estéreo horizontal con validación estricta de entradas finitas. |
| `VrAudioSceneMixer` | Evalúa todos los `VrSpatialAudioEmitter`, aplica zonas activas, descarta silenciosos y devuelve top-N `VrSpatialEmitterMix`. |
| `VrAcousticZone` & `VrAcousticEnvironment` | Volúmenes esféricos con presets (`openAir`, `smallRoom`, `concertHall`, `corridor`, `underwater`, `cyberArena`). |
| `VrProximityAudioPolicy` | Compuerta fail-closed por mundo/instancia, consentimiento mutuo, mute y bloqueo. |
| `VrProceduralSfx` | Síntesis determinista (`click`, `clack`, `whoosh`, `step`, `ding`, `pop`, `thump`, `heartbeat`), espacialización y codificador WAV PCM16. |
| `VrWorldAmbience` | Generación de capas ambientales continuas para escenas VR. |

---

## Verificación

```sh
dart analyze
dart test
dart run example/vrlizate_spatial_audio_example.dart
```

## Licencia

Apache License 2.0 — consulta [LICENSE](LICENSE).
