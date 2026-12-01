import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lxbox/models/custom_rule.dart';
import 'package:lxbox/screens/custom_rule_edit/edit_controller.dart';
import 'package:lxbox/screens/custom_rule_edit/sections/conditions_section.dart';
import 'package:lxbox/services/platform_features.dart';
import 'package:lxbox/widgets/wifi_entry.dart';

void main() {
  Future<CustomRuleEditController> pumpSection(
    WidgetTester tester, {
    bool isIos = true,
    List<String> networks = const ['HomeWiFi'],
    List<String> networkTypes = const [],
    ConditionAssist? assist,
  }) async {
    PlatformFeatures.isIosForTesting = isIos;
    addTearDown(() => PlatformFeatures.isIosForTesting = null);
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final controller = CustomRuleEditController(
      initial: CustomRuleTree.flat(
        id: 'wifi-rule',
        name: 'Wi-Fi rule',
        wifiSsids: networks,
        networkTypes: networkTypes,
        outbound: 'direct-out',
      ),
      preset: null,
      existingNames: const {},
    );
    addTearDown(controller.dispose);
    await tester.pumpWidget(MaterialApp(
      home: CustomRuleEditScope(
        notifier: controller,
        child: Scaffold(
          body: SingleChildScrollView(
            child: ConditionsSection(
              stack: controller.stack,
              assist: assist ??
                  ConditionAssist(
                    pickApps: (_) async => null,
                    addCurrentWifi: () async => const [],
                    pickSavedWifi: () async => const [],
                    manualWifi: () async => const [],
                    onOpenWifiPermissions: () {},
                  ),
            ),
          ),
        ),
      ),
    ));
    await tester.pumpAndSettle();
    return controller;
  }

  Finder field(String key) => find.descendant(
        of: find.byKey(ValueKey('$key#field')),
        matching: find.byType(TextField),
      );

  for (final isIos in [true, false]) {
    testWidgets('Wi-Fi conditions show saved networks and helpers: iOS=$isIos',
        (tester) async {
      await pumpSection(tester, isIos: isIos);

      expect(tester.widget<TextField>(field('wifi_ssid')).controller!.text,
          'HomeWiFi');
      expect(field('wifi_bssid'), findsOneWidget);
      expect(find.text('Add current'), findsOneWidget);
      expect(find.text('Pick saved'), findsOneWidget);
      expect(find.text('Manual'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
    });
  }

  testWidgets('a cellular condition alone has no Wi-Fi helpers', (tester) async {
    await pumpSection(tester,
        networks: const [], networkTypes: const ['cellular']);

    expect(field('wifi_ssid'), findsNothing);
    expect(find.text('Add current'), findsNothing);
    expect(find.text('Pick saved'), findsNothing);
    expect(find.text('Manual'), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });

  testWidgets('iOS Wi-Fi helpers append networks without permission prompts',
      (tester) async {
    final calls = <String>[];
    final controller = await pumpSection(tester,
        assist: ConditionAssist(
          pickApps: (_) async => null,
          addCurrentWifi: () async {
            calls.add('current');
            return const [WifiEntry('CurrentWiFi', 'AA:BB:CC:DD:EE:01')];
          },
          pickSavedWifi: () async {
            calls.add('saved');
            return const [
              WifiEntry('HomeWiFi', ''),
              WifiEntry('SavedWiFi', 'AA:BB:CC:DD:EE:02'),
            ];
          },
          manualWifi: () async {
            calls.add('manual');
            return const [WifiEntry('ManualWiFi', 'AA:BB:CC:DD:EE:03')];
          },
          onOpenWifiPermissions: () => calls.add('permissions'),
        ));

    for (final label in ['Add current', 'Pick saved', 'Manual']) {
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
    }

    final saved = controller.snapshot();
    expect(calls, ['current', 'saved', 'manual']);
    expect(saved.wifiSsids,
        ['HomeWiFi', 'CurrentWiFi', 'SavedWiFi', 'ManualWiFi']);
    expect(saved.wifiBssids,
        ['aa:bb:cc:dd:ee:01', 'aa:bb:cc:dd:ee:02', 'aa:bb:cc:dd:ee:03']);
    expect(find.byType(AlertDialog), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });
}
