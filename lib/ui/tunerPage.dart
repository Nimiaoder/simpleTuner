import 'package:flutter/material.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import '../controller/tunerController.dart';
import '../app/appColors.dart';
import 'menu/appMenu.dart';
import 'widget/woodBackground.dart';
import 'widget/glassPanel.dart';
import 'widget/headstockView.dart';
import 'widget/selectorBar.dart';
import 'widget/tunerGauge.dart';

class TunerPage extends StatefulWidget {
  const TunerPage({super.key});
  @override
  State<TunerPage> createState() => _TunerPageState();
}

class _TunerPageState extends State<TunerPage> {
  final _controller = TunerController();
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onHide: _controller.stop,
      onShow: _controller.restart,
    );
    WakelockPlus.enable();
    _controller.load().then((_) => _controller.start());
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    WakelockPlus.disable();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        drawer: AppMenu(controller: _controller),
        body: WoodBackground(
          child: SafeArea(
            child: ListenableBuilder(
              listenable: _controller,
              builder: (context, _) => Padding(
                padding: const EdgeInsets.all(10),
                child: Column(children: [
                  Row(children: [
                    Builder(
                      builder: (context) => IconButton(
                          onPressed: Scaffold.of(context).openDrawer,
                          icon: const Icon(Icons.menu),
                          tooltip: '選單'),
                    ),
                    const Text('簡易調音器',
                        style: TextStyle(
                            fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.ink)),
                  ]),
                  GlassPanel(child: SelectorBar(controller: _controller)),
                  const SizedBox(height: 8),
                  Expanded(
                      flex: 6,
                      child: GlassPanel(child: HeadstockView(controller: _controller))),
                  if (!_controller.hasPermission)
                    TextButton(
                      onPressed: _controller.start,
                      child: const Text('無法使用麥克風。請到系統設定允許權限後，點此重試'),
                    ),
                  const SizedBox(height: 8),
                  Expanded(
                      flex: 4, child: GlassPanel(child: TunerGauge(controller: _controller))),
                ]),
              ),
            ),
          ),
        ),
      );
}
