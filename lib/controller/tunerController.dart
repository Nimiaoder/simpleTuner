import 'dart:async';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import '../audio/micService.dart';
import '../audio/pitchDetector.dart';
import '../audio/pitchStabilizer.dart';
import '../audio/tonePlayer.dart';
import '../data/tuningCatalog.dart';
import '../model/headStyle.dart';
import '../model/inputStats.dart';
import '../model/instrument.dart';
import '../model/musicNote.dart';
import '../model/tuning.dart';
import '../service/settingsStore.dart';

/// 調音器的狀態與邏輯，畫面只負責顯示
class TunerController extends ChangeNotifier {
  static const inTuneCents = 5.0;
  static const defaultA4 = 440.0, minA4 = 430.0, maxA4 = 450.0;

  TunerController() {
    _player.onComplete.listen((_) => stopTone());
  }

  final _mic = MicService();
  final _player = TonePlayer();
  bool isPlaying = false;
  final _detector = PitchDetector(MicService.sampleRate);
  final _store = SettingsStore();
  final _stabilizer = PitchStabilizer();

  /// 每個收音區塊更新一次，只給診斷畫面使用
  final inputStats = ValueNotifier<InputStats>(InputStats.empty);
  String get micSourceLabel => _mic.sourceLabel;

  /// 收音中斷偵測：太久沒收到資料就重新連線
  static const _stallTimeout = Duration(seconds: 3);
  Timer? _watchdog;
  DateTime _lastFrameAt = DateTime.now();

  Instrument instrument = instrumentCatalog.first;
  late Tuning tuning = instrument.tunings.first;
  late HeadStyle headStyle = instrument.headStyles.first;
  double a4 = defaultA4;
  bool autoMode = true;

  int selectedString = 0;
  double? frequency;
  double cents = 0;
  bool hasPermission = true;
  final Set<int> tunedStrings = {};

  bool _listening = false;
  int _candidate = 0, _candidateHits = 0, _inTuneHits = 0, _silentFrames = 0;

  List<MusicNote> get notes => tuning.notes;
  bool get isInTune => frequency != null && cents.abs() <= inTuneCents;

  /// 畫面上的弦號：最高音弦為第 1 弦
  int stringNumber(int index) => notes.length - index;

  Future<void> load() async {
    final id = await _store.read('instrument');
    instrument = instrumentCatalog.firstWhere((e) => e.id == id,
        orElse: () => instrumentCatalog.first);
    final tuningId = await _store.read('tuning');
    tuning = instrument.tunings.firstWhere((e) => e.id == tuningId,
        orElse: () => instrument.tunings.first);
    final styleId = await _store.read('headStyle');
    headStyle = instrument.headStyles.firstWhere((e) => e.id == styleId,
        orElse: () => instrument.headStyles.first);
    a4 = double.tryParse(await _store.read('a4') ?? '') ?? defaultA4;
    notifyListeners();
  }

  Future<void> start() async {
    if (_listening || isPlaying) return;
    _listening = true;
    try {
      hasPermission = await _mic.start(_onFrame);
    } catch (e) {
      debugPrint('麥克風啟動失敗: $e');
      hasPermission = false;
    }
    _listening = hasPermission;
    if (_listening) _startWatchdog();
    notifyListeners();
  }

  /// 播放目前弦的標準音，期間暫停收音
  Future<void> playTone() async {
    isPlaying = true;
    _listening = false;
    _clearReading();
    try {
      await _mic.stop();
      if (!isPlaying) return;
      await _player.play(notes[selectedString].frequency(a4));
    } catch (e) {
      debugPrint('播放失敗: $e');
      await stopTone();
    }
  }

  Future<void> stopTone() async {
    if (!isPlaying) return;
    isPlaying = false;
    notifyListeners();
    await _player.stop();
    await start();
  }

  /// 重新建立收音連線並重設底噪估計 (回到前景、收音中斷時使用)
  Future<void> restart() async {
    _listening = false;
    await _mic.stop();
    _detector.resetNoiseFloor();
    _clearReading();
    await start();
  }

  void _startWatchdog() {
    _lastFrameAt = DateTime.now();
    _watchdog?.cancel();
    _watchdog = Timer.periodic(const Duration(seconds: 1), (_) {
      final stalled = DateTime.now().difference(_lastFrameAt) > _stallTimeout;
      if (_listening && !isPlaying && stalled) {
        _lastFrameAt = DateTime.now();
        restart();
      }
    });
  }

  Future<void> stop() async {
    _watchdog?.cancel();
    isPlaying = false;
    await _player.stop();
    _listening = false;
    await _mic.stop();
    _clearReading();
  }

  void selectInstrument(Instrument value) {
    instrument = value;
    headStyle = value.headStyles.first;
    _store.write('instrument', value.id);
    _store.write('headStyle', headStyle.id);
    selectTuning(value.tunings.first);
  }

  void selectTuning(Tuning value) {
    stopTone();
    tuning = value;
    selectedString = 0;
    tunedStrings.clear();
    _store.write('tuning', value.id);
    _clearReading();
  }

  void selectHeadStyle(HeadStyle value) {
    headStyle = value;
    _store.write('headStyle', value.id);
    notifyListeners();
  }

  void changeA4(int delta) {
    stopTone();
    a4 = (a4 + delta).clamp(minA4, maxA4).toDouble();
    tunedStrings.clear();
    _store.write('a4', a4);
    _clearReading();
  }

  void resetA4() => changeA4((defaultA4 - a4).round());

  /// 手動點選某條弦 (同時關閉自動判斷)
  void selectString(int index) {
    autoMode = false;
    selectedString = index;
    _clearReading();
    if (isPlaying) playTone();
  }

  void setAutoMode(bool value) {
    stopTone();
    autoMode = value;
    _clearReading();
  }

  void _clearReading() {
    _stabilizer.reset();
    frequency = null;
    cents = 0;
    _inTuneHits = 0;
    notifyListeners();
  }

  void _onFrame(Float64List frame) {
    _lastFrameAt = DateTime.now();
    if (isPlaying) return;
    final raw = _detector.detect(frame, sustaining: frequency != null);
    inputStats.value = _detector.stats;
    final hz = raw != null && _isPlausible(raw) ? _stabilizer.add(raw) : null;
    if (hz == null) {
      if (++_silentFrames == 25) _clearReading(); // 約 0.6 秒無聲後歸位
      return;
    }
    _silentFrames = 0;
    var value = hz;

    if (autoMode) {
      // 沒有任何弦接近、但低八度有，視為泛音
      if (!_isNearString(value) && _isNearString(value / 2)) value /= 2;
      _detectString(value);
    }
    final target = notes[selectedString];
    // 撥弦時常偵測到高八度泛音，折回目標八度
    if ((target.centsFrom(value, a4) - 1200).abs() < 100) {
      value /= 2;
    }
    frequency = value;
    cents = target.centsFrom(value, a4);
    _checkInTune();
    notifyListeners();
  }

  /// 這個音高是否可能來自目前的樂器：
  /// 要在樂器音域內 (高八度泛音仍保留)；手動選弦時還要接近目標音
  bool _isPlausible(double hz) {
    if (hz < notes.first.frequency(a4) * 0.8 || hz > notes.last.frequency(a4) * 2.2) return false;
    if (autoMode) return true;
    final target = notes[selectedString];
    return target.centsFrom(hz, a4).abs() < 400 || target.centsFrom(hz / 2, a4).abs() < 400;
  }

  bool _isNearString(double hz) =>
      notes.any((note) => note.centsFrom(hz, a4).abs() < 100);

  /// 連續 2 次最接近同一條弦就切換
  void _detectString(double hz) {
    var best = 0;
    for (var i = 1; i < notes.length; i++) {
      if (notes[i].centsFrom(hz, a4).abs() < notes[best].centsFrom(hz, a4).abs()) best = i;
    }
    _candidateHits = best == _candidate ? _candidateHits + 1 : 1;
    _candidate = best;
    if (_candidateHits >= 2 && selectedString != best) {
      selectedString = best;
      _inTuneHits = 0;
    }
  }

  void _checkInTune() {
    _inTuneHits = isInTune ? _inTuneHits + 1 : 0;
    if (_inTuneHits == 20) {
      tunedStrings.add(selectedString);
      HapticFeedback.mediumImpact();
    } else if (cents.abs() > 15) {
      tunedStrings.remove(selectedString);
    }
  }

  @override
  void dispose() {
    _watchdog?.cancel();
    inputStats.dispose();
    unawaited(_mic.dispose());
    unawaited(_player.dispose());
    super.dispose();
  }
}
