import 'package:flutter/material.dart';
import '../ui/tunerPage.dart';
import 'appColors.dart';

class TunerApp extends StatelessWidget {
  const TunerApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: '簡易調音器',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          brightness: Brightness.light,
          colorSchemeSeed: AppColors.brass,
          scaffoldBackgroundColor: AppColors.background,
        ),
        home: const TunerPage(),
      );
}
