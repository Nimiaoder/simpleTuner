import 'dart:io';
import 'package:audioplayers/audioplayers.dart';
import 'toneSynthesizer.dart';

/// 播放標準音
class TonePlayer {
  final _player = AudioPlayer();
  final _synthesizer = ToneSynthesizer();

  /// 播放自然結束時觸發
  Stream<void> get onComplete => _player.onPlayerComplete;

  Future<void> play(double hz) async {
    await _player.stop();
    final file = File('${Directory.systemTemp.path}/tone${(hz * 100).round()}.wav');
    await file.writeAsBytes(_synthesizer.createWav(hz), flush: true);
    await _player.play(DeviceFileSource(file.path));
  }

  Future<void> stop() => _player.stop();

  Future<void> dispose() => _player.dispose();
}
