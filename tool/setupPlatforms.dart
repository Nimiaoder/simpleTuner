import 'dart:io';

/// 產生 android/ios 資料夾並設定 App 名稱與麥克風權限。用法：dart tool/setupPlatforms.dart
Future<void> main() async {
  final result = await Process.run(
      'flutter', ['create', '--platforms=android,ios', '--project-name', 'simpletuner', '.'],
      runInShell: true);
  stdout.write(result.stdout);
  if (result.exitCode != 0) {
    stderr.write(result.stderr);
    exit(result.exitCode);
  }

  patch('android/app/src/main/AndroidManifest.xml', (text) {
    text = text.replaceFirst(RegExp(r'android:label="[^"]*"'), 'android:label="簡易調音器"');
    if (!text.contains('RECORD_AUDIO')) {
      text = text.replaceFirst('<application',
          '<uses-permission android:name="android.permission.RECORD_AUDIO"/>\n    <application');
    }
    return text;
  });

  patch('ios/Runner/Info.plist', (text) {
    text = text.replaceFirst(RegExp(r'<key>CFBundleDisplayName</key>\s*<string>[^<]*</string>'),
        '<key>CFBundleDisplayName</key>\n\t<string>簡易調音器</string>');
    if (!text.contains('NSMicrophoneUsageDescription')) {
      text = text.replaceFirst('<dict>',
          '<dict>\n\t<key>NSMicrophoneUsageDescription</key>\n\t<string>需要使用麥克風來偵測樂器音高</string>');
    }
    return text;
  });

  final sample = File('test/widget_test.dart');
  if (sample.existsSync()) sample.deleteSync();
  stdout.writeln('設定完成');
}

void patch(String path, String Function(String) edit) {
  final file = File(path);
  file.writeAsStringSync(edit(file.readAsStringSync()));
}
