import 'package:flutter/material.dart';

import '../../controllers/home_controller.dart';
import '../../services/l10n/locale_controller.dart';
import '../../services/platform_features.dart';
import '../speed_test_screen.dart';
import 'stun_tab.dart';
import 'url_check_tab.dart';
import '../../widgets/focus_safe_tab_bar_view.dart';

/// §687 — вкладки раздела Diagnostics в порядке показа.
enum DiagnosticsTab { urlCheck, stun, speedTest }

/// §687 — раздел Diagnostics: URL Check | STUN [UDP] (§774) | Speed Test. Обе вкладки держат
/// состояние при переключении (идущий тест не обрывается).
class DiagnosticsScreen extends StatelessWidget {
  const DiagnosticsScreen({
    super.key,
    required this.homeController,
    this.initialTab = DiagnosticsTab.urlCheck,
  });

  final HomeController homeController;
  final DiagnosticsTab initialTab;

  @override
  Widget build(BuildContext context) {
    final showStun = PlatformFeatures.canRunStunTest;
    final tabs = [
      DiagnosticsTab.urlCheck,
      if (showStun) DiagnosticsTab.stun,
      DiagnosticsTab.speedTest,
    ];
    final initialIndex = tabs.indexOf(initialTab);
    return DefaultTabController(
      length: tabs.length,
      initialIndex: initialIndex < 0 ? 0 : initialIndex,
      child: Scaffold(
        appBar: AppBar(
          title: Text(getLocalText.s("Diagnostics")),
          bottom: TabBar(
            tabs: [
              Tab(
                icon: const Icon(Icons.travel_explore),
                text: getLocalText.s("URL Check"),
              ),
              if (showStun)
                Tab(
                  icon: const Icon(Icons.swap_vert),
                  text: getLocalText.s("STUN [UDP]"),
                ),
              Tab(
                icon: const Icon(Icons.speed_outlined),
                text: getLocalText.s("Speed Test"),
              ),
            ],
          ),
        ),
        body: FocusSafeTabBarView(
          children: [
            UrlCheckTab(homeController: homeController),
            if (showStun) StunTab(homeController: homeController),
            SpeedTestScreen(homeController: homeController, embedded: true),
          ],
        ),
      ),
    );
  }
}
