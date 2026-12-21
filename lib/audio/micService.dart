import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'package:record/record.dart';

/// 麥克風串流：輸出固定長度、彼此重疊的取樣區塊
class MicService {
  static const sampleRate = 44100;
  static const _frameSize = 4096, _hopSize = 1024;

  final _recorder = AudioRecorder();
  final List<double> _buffer = [];
  StreamSubscription<Uint8List>? _subscription;
  int? _oddByte;
  String sourceLabel = '';

  /// 回傳 false 代表沒有麥克風權限
  Future<bool> start(void Function(Float64List frame) onFrame) async {
    if (!await _recorder.hasPermission()) return false;
    Stream<Uint8List> stream;
    try {
      stream = await _recorder.startStream(_config(AndroidAudioSource.unprocessed));
      sourceLabel = Platform.isAndroid ? '未處理麥克風' : 'iOS 內建麥克風';
    } catch (_) {
      // 部分機型不支援未處理音源，改用一般麥克風
      stream = await _recorder.startStream(_config(AndroidAudioSource.mic));
      sourceLabel = '一般麥克風';
    }
    _subscription = stream.listen((chunk) {
      _append(chunk);
      if (_buffer.length < _frameSize) return;
      // 只分析最新的區塊，避免處理不及造成延遲累積
      final skip = (_buffer.length - _frameSize) ~/ _hopSize * _hopSize;
      onFrame(Float64List.fromList(_buffer.sublist(skip, skip + _frameSize)));
      _buffer.removeRange(0, skip + _hopSize);
    });
    return true;
  }

  /// 兩個平台共用的收音設定：一律使用手機內建麥克風，並關閉所有語音處理
  /// (降噪、回音消除、自動增益)，因為這些處理針對人聲，會把持續的琴音當成雜訊壓掉。
  /// [source] 只對 Android 有效，iOS 沒有對應的選項。
  RecordConfig _config(AndroidAudioSource source) => RecordConfig(
        encoder: AudioEncoder.pcm16bits,
        sampleRate: sampleRate,
        numChannels: 1,
        streamBufferSize: 2048,
        autoGain: false,
        echoCancel: false,
        noiseSuppress: false,
        androidConfig: AndroidRecordConfig(audioSource: source, manageBluetooth: false),
        iosConfig: const IosRecordConfig(
          // 不含 allowBluetooth：避免輸入被切到藍牙耳機麥克風 (A2DP 只影響輸出)
          categoryOptions: [
            IosAudioCategoryOption.defaultToSpeaker,
            IosAudioCategoryOption.allowBluetoothA2DP,
          ],
          // 否則 iOS 錄音期間不會有調準時的震動提示
          allowHapticsAndSystemSoundsDuringRecording: true,
        ),
      );

  void _append(Uint8List chunk) {
    final bytes = _oddByte == null ? chunk : Uint8List.fromList([_oddByte!, ...chunk]);
    final data = ByteData.sublistView(bytes);
    for (var i = 0; i + 1 < bytes.length; i += 2) {
      _buffer.add(data.getInt16(i, Endian.little) / 32768);
    }
    _oddByte = bytes.length.isOdd ? bytes.last : null;
  }

  Future<void> stop() async {
    await _subscription?.cancel();
    _subscription = null;
    await _recorder.stop();
    _buffer.clear();
    _oddByte = null;
  }

  Future<void> dispose() async {
    await stop();
    await _recorder.dispose();
  }
}
