import 'package:vector_math/vector_math.dart' as vm;
import 'package:vrlizate_core/vrlizate_core.dart';

import '../../utils/constants/vr_spatial_audio_constants.dart';
import '../../utils/enums/vr_acoustic_environment.dart';
import 'vr_spatial_audio_evaluator.dart';

/// Pure Dart implementation of [VrSpatialAudioService] backed by
/// [VrSpatialAudioEvaluator], injectable via `Bind.contract`.
class VrSpatialAudioServiceImpl implements VrSpatialAudioService {
  const VrSpatialAudioServiceImpl();

  @override
  (double gain, double pan) evaluateAttenuation({
    required vm.Vector3 source,
    required vm.Vector3 listener,
    required double listenerYaw,
    double minDistance = VrSpatialAudioConstants.defaultMinDistance,
    double maxDistance = VrSpatialAudioConstants.defaultMaxDistance,
    double rolloff = VrSpatialAudioConstants.defaultRolloff,
  }) {
    return VrSpatialAudioEvaluator.evaluate(
      source: source,
      listener: listener,
      listenerYaw: listenerYaw,
      minDistance: minDistance,
      maxDistance: maxDistance,
      rolloff: rolloff,
    );
  }
}

/// Pure Dart implementation of [VrAcousticProfileRepository] mapping named
/// [VrAcousticEnvironment] presets to `(minDistance, maxDistance, rolloff)`.
class VrAcousticProfileRepositoryImpl implements VrAcousticProfileRepository {
  const VrAcousticProfileRepositoryImpl();

  @override
  (double minDistance, double maxDistance, double rolloff) resolveProfile(
    String environmentId,
  ) {
    final env = VrAcousticEnvironment.values.where(
      (e) => e.name.toLowerCase() == environmentId.toLowerCase(),
    );
    switch (env.isEmpty ? VrAcousticEnvironment.openAir : env.first) {
      case VrAcousticEnvironment.smallRoom:
        return (0.8, 12.0, 1.3);
      case VrAcousticEnvironment.concertHall:
        return (2.0, 48.0, 0.75);
      case VrAcousticEnvironment.corridor:
        return (1.0, 20.0, 1.15);
      case VrAcousticEnvironment.underwater:
        return (1.5, 16.0, 1.8);
      case VrAcousticEnvironment.cyberArena:
        return (2.5, 64.0, 0.65);
      case VrAcousticEnvironment.openAir:
        return (
          VrSpatialAudioConstants.defaultMinDistance,
          VrSpatialAudioConstants.defaultMaxDistance,
          VrSpatialAudioConstants.defaultRolloff,
        );
    }
  }
}
