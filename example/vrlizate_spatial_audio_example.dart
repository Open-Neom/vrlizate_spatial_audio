import 'package:vector_math/vector_math.dart' as vm;
import 'package:vrlizate_spatial_audio/vrlizate_spatial_audio.dart';

/// Minimal example evaluating distance gain and horizontal stereo pan.
(double gain, double pan) evaluateCueMix() {
  return VrSpatialAudioEvaluator.evaluate(
    source: vm.Vector3(2.0, 1.6, -3.0),
    listener: vm.Vector3(0.0, 1.6, 0.0),
    listenerYaw: 0.0,
  );
}

void main() {
  final (gain, pan) = evaluateCueMix();
  assert(gain >= 0.0 && gain <= 1.0 && pan >= -1.0 && pan <= 1.0);
}
