import '../model/headStyle.dart';
import '../model/instrument.dart';
import '../model/tuning.dart';

/// 新增樂器、調弦法或琴頭樣式只需要改這個檔案
const List<Instrument> instrumentCatalog = [
  Instrument('guitar6', '吉他 (6弦)', [
    Tuning('standard', '標準調弦', [40, 45, 50, 55, 59, 64]),
    Tuning('dropD', 'Drop D', [38, 45, 50, 55, 59, 64]),
    Tuning('halfDown', '降半音', [39, 44, 49, 54, 58, 63], useFlats: true),
    Tuning('fullDown', '降全音', [38, 43, 48, 53, 57, 62]),
    Tuning('openG', 'Open G', [38, 43, 50, 55, 59, 62]),
    Tuning('openD', 'Open D', [38, 45, 50, 54, 57, 62]),
    Tuning('dadgad', 'DADGAD', [38, 45, 50, 55, 57, 62]),
  ], [
    HeadStyle('threeThree', '3+3 琴頭（3+3 Headstock）', 3),
    HeadStyle('sixLeft', '6-in-line 琴頭（單側六弦鈕）', 6),
    HeadStyle('sixRight', '反向 6-in-line 琴頭（Reverse Headstock）', 0),
  ]),
  Instrument('bass4', '貝斯 (4弦)', [
    Tuning('standard', '標準調弦', [28, 33, 38, 43]),
    Tuning('dropD', 'Drop D', [26, 33, 38, 43]),
    Tuning('halfDown', '降半音', [27, 32, 37, 42], useFlats: true),
  ], [
    HeadStyle('fourLeft', '4-in-line 琴頭（單側四弦鈕）', 4),
    HeadStyle('twoTwo', '2+2 琴頭（2+2 Headstock）', 2),
    HeadStyle('threeOne', '3+1 琴頭（3+1 Headstock）', 3),
    HeadStyle('fourRight', '反向 4-in-line 琴頭（Reverse Headstock）', 0),
  ]),
  Instrument('bass5', '貝斯 (5弦)', [
    Tuning('standard', '標準調弦', [23, 28, 33, 38, 43]),
    Tuning('halfDown', '降半音', [22, 27, 32, 37, 42], useFlats: true),
  ], [
    HeadStyle('fourOne', '4+1 琴頭（4+1 Headstock）', 4),
    HeadStyle('threeTwo', '3+2 琴頭（3+2 Headstock）', 3),
    HeadStyle('fiveLeft', '5-in-line 琴頭（單側五弦鈕）', 5),
  ]),
  Instrument('guitar7', '吉他 (7弦)', [
    Tuning('standard', '標準調弦', [35, 40, 45, 50, 55, 59, 64]),
    Tuning('dropA', 'Drop A', [33, 40, 45, 50, 55, 59, 64]),
  ], [
    HeadStyle('fourThree', '4+3 琴頭（4+3 Headstock）', 4),
    HeadStyle('sevenLeft', '7-in-line 琴頭（單側七弦鈕）', 7),
  ]),
];
