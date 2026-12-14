import 'dart:async';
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

  /// 回傳 false 代表沒有麥克風權限
  Future<bool> start(void Function(Float64List frame) onFrame) async {
    if (!await _recorder.hasPermission()) return false;
    final stream = await _recorder.startStream(const RecordConfig(
      encoder: AudioEncoder.pcm16bits,
      sampleRate: sampleRate,
      numChannels: 1,
      streamBufferSize: 2048,
    ));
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
