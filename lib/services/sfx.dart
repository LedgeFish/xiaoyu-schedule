import 'package:audioplayers/audioplayers.dart';

/// 极简音效：撕胶带、笔尖划纸。资源是代码里合成的 wav（见 tool/gen_audio.py）。
class Sfx {
  Sfx._();

  static final Sfx instance = Sfx._();

  final AudioPlayer _tape = AudioPlayer();
  final AudioPlayer _marker = AudioPlayer();
  bool _ready = false;
  bool _failed = false;

  Future<void> _ensure() async {
    if (_ready || _failed) return;
    _ready = true;
    try {
      await _tape.setReleaseMode(ReleaseMode.stop);
      await _marker.setReleaseMode(ReleaseMode.stop);
      await _tape.setVolume(0.9);
      await _marker.setVolume(0.75);
      await _tape.setSource(AssetSource('audio/tape_peel.wav'));
      await _marker.setSource(AssetSource('audio/pen_scratch.wav'));
    } catch (_) {
      _failed = true;
    }
  }

  Future<void> init() => _ensure();

  Future<void> tape() async {
    await _ensure();
    try {
      await _tape.seek(Duration.zero);
      await _tape.resume();
    } catch (_) {
      // 音效失败不影响交互
    }
  }

  Future<void> marker() async {
    await _ensure();
    try {
      await _marker.seek(Duration.zero);
      await _marker.resume();
    } catch (_) {}
  }
}
