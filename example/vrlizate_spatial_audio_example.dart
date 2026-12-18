import 'dart:math' as math;

import 'package:vector_math/vector_math.dart' as vm;
import 'package:vrlizate_spatial_audio/vrlizate_spatial_audio.dart';

/// Escenario 1: Curva espacial 3D (ganancia por distancia + paneo estéreo según giro de cabeza).
void scenarioHeadTrackedStereoPan() {
  final source = vm.Vector3(4.0, 1.6, -2.0); // A la derecha y al frente
  final listener = vm.Vector3(0.0, 1.6, 0.0);

  final (gainFront, panFront) = VrSpatialAudioEvaluator.evaluate(
    source: source,
    listener: listener,
    listenerYaw: 0.0, // Mirando a -Z
  );
  // Al girar la cabeza 90° a la derecha (+pi/2), la fuente pasa al frente (pan ~ 0)
  final (_, panTurnedRight) = VrSpatialAudioEvaluator.evaluate(
    source: source,
    listener: listener,
    listenerYaw: math.pi / 2,
  );

  assert(gainFront > 0 && panFront > 0.5);
  assert(panTurnedRight.abs() < panFront.abs());
  print(
    '[1] Mirando frente: gain=${gainFront.toStringAsFixed(2)}, '
    'pan=${panFront.toStringAsFixed(2)} | Girando cabeza: pan=${panTurnedRight.toStringAsFixed(2)}',
  );
}

/// Escenario 2: Mezclador multi-emisor con zonas acústicas (reverb + low-pass) y prioridad top-N.
void scenarioAcousticZonesAndMixer() {
  final club = VrWorldAddress(worldId: 'vrlizate.club', instanceId: 'main');
  final mixer = VrAudioSceneMixer(maxActiveEmitters: 2)
    ..addZone(
      VrAcousticZone.fromEnvironment(
        id: 'zone.hall',
        world: club,
        center: vm.Vector3.zero(),
        radiusMeters: 25.0,
        environment: VrAcousticEnvironment.concertHall,
      ),
    );

  final mixes = mixer.evaluateScene(
    listenerWorld: club,
    listenerPosition: vm.Vector3(0, 1.6, 0),
    listenerYaw: 0.0,
    emitters: [
      VrSpatialAudioEmitter(
        id: 'dj-stage',
        world: club,
        position: vm.Vector3(0, 2.0, -6.0),
        priority: 20,
      ),
      VrSpatialAudioEmitter(
        id: 'bar-chatter',
        world: club,
        position: vm.Vector3(-4, 1.6, -3.0),
        priority: 10,
      ),
      VrSpatialAudioEmitter(
        id: 'distant-hum',
        world: club,
        position: vm.Vector3(8, 1.6, -12.0),
        priority: 1,
      ),
    ],
  );

  assert(mixes.length == 2 && mixes.first.emitterId == 'dj-stage');
  print(
    '[2] Mezclador seleccionó top-${mixes.length}: ${mixes.map((m) => m.emitterId).join(', ')} '
    '(ambiente=${mixes.first.environment.name}, reverb=${mixes.first.reverbWetMix})',
  );
}

/// Escenario 3: Política de privacidad de voz por proximidad + síntesis de foley WAV sin assets.
void scenarioVoicePolicyAndProceduralWav() {
  final plaza = VrWorldAddress(worldId: 'vrlizate.plaza', instanceId: 'room-a');
  final policy = VrProximityAudioPolicy();

  // Solo suena si ambos están en la misma instancia y dieron consentimiento explícito.
  final allowed = policy.evaluate(
    sourceSpace: plaza,
    listenerSpace: plaza,
    source: vm.Vector3(-2.5, 1.6, -1.0),
    listener: vm.Vector3(0, 1.6, 0),
    listenerYaw: 0.0,
    sourceOptedIn: true,
    listenerOptedIn: true,
  );
  final denied = policy.evaluate(
    sourceSpace: plaza,
    listenerSpace: plaza,
    source: vm.Vector3(-2.5, 1.6, -1.0),
    listener: vm.Vector3(0, 1.6, 0),
    listenerYaw: 0.0,
    sourceOptedIn: true,
    listenerOptedIn: false,
  );
  assert(allowed.$1 > 0 && denied == (0.0, 0.0));

  // Síntesis procedural cero-assets: clic UI espacializado a la derecha y codificado en WAV PCM16.
  final monoClick = VrProceduralSfx.click(sampleRate: 16000, volume: 0.8);
  final stereo = VrProceduralSfx.spatializeStereo(
    mono: monoClick,
    source: vm.Vector3(3.0, 1.6, -1.0),
    listener: vm.Vector3(0.0, 1.6, 0.0),
    listenerYaw: 0.0,
  );
  final wavBytes = VrProceduralSfx.encodeWavPcm16(
    stereo,
    sampleRate: 16000,
    channels: 2,
  );
  assert(wavBytes.length > 44);
  print(
    '[3] Política voz: permitido=${allowed.$1.toStringAsFixed(2)}, sin consentimiento=${denied.$1}; '
    'WAV procedural generado: ${wavBytes.length} bytes',
  );
}

void main() {
  scenarioHeadTrackedStereoPan();
  scenarioAcousticZonesAndMixer();
  scenarioVoicePolicyAndProceduralWav();
}
