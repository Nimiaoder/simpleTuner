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
    HeadStyle('threeThree', '左3 右3', 3),
    HeadStyle('sixLeft', '6顆同在左側', 6),
    HeadStyle('sixRight', '6顆同在右側', 0),
  ]),
  Instrument('bass4', '貝斯 (4弦)', [
    Tuning('standard', '標準調弦', [28, 33, 38, 43]),
    Tuning('dropD', 'Drop D', [26, 33, 38, 43]),
    Tuning('halfDown', '降半音', [27, 32, 37, 42], useFlats: true),
  ], [
    HeadStyle('fourLeft', '4顆同在左側', 4),
    HeadStyle('twoTwo', '左2 右2', 2),
    HeadStyle('threeOne', '左3 右1', 3),
    HeadStyle('fourRight', '4顆同在右側', 0),
  ]),
  Instrument('bass5', '貝斯 (5弦)', [
    Tuning('standard', '標準調弦', [23, 28, 33, 38, 43]),
    Tuning('halfDown', '降半音', [22, 27, 32, 37, 42], useFlats: true),
  ], [
    HeadStyle('fourOne', '左4 右1', 4),
    HeadStyle('threeTwo', '左3 右2', 3),
    HeadStyle('fiveLeft', '5顆同在左側', 5),
  ]),
  Instrument('guitar7', '吉他 (7弦)', [
    Tuning('standard', '標準調弦', [35, 40, 45, 50, 55, 59, 64]),
    Tuning('dropA', 'Drop A', [33, 40, 45, 50, 55, 59, 64]),
  ], [
    HeadStyle('fourThree', '左4 右3', 4),
    HeadStyle('sevenLeft', '7顆同在左側', 7),
  ]),
];
