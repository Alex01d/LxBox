import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lxbox/controllers/home_controller.dart';
import 'package:lxbox/screens/diagnostics/diagnostics_screen.dart';
import 'package:lxbox/screens/diagnostics/stun_tab.dart';
import 'package:lxbox/screens/diagnostics/url_check_tab.dart';
import 'package:lxbox/screens/speed_test_screen.dart';
import 'package:lxbox/services/diagnostics/diagnostic_check.dart';
import 'package:lxbox/services/platform_features.dart';
import 'package:lxbox/services/template_loader.dart';
import 'package:lxbox/vpn/platform_channels.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  const methods = MethodChannel(PlatformChannels.methods);
  late List<String> stunCalls;

  setUp(() async {
    stunCalls = [];
    await DiagnosticTargets.load();
    await TemplateLoader.load();
    messenger.setMockMethodCallHandler(methods, (call) async {
      if (call.method.toLowerCase().contains('stun')) {
        stunCalls.add(call.method);
      }
      return null;
    });
  });

  tearDown(() {
    PlatformFeatures.isIosForTesting = null;
    TemplateLoader.invalidate();
    messenger.setMockMethodCallHandler(methods, null);
  });

  Future<void> pumpDiagnostics(
    WidgetTester tester, {
    required bool isIos,
    required DiagnosticsTab initialTab,
  }) async {
    PlatformFeatures.isIosForTesting = isIos;
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final home = HomeController();
    addTearDown(home.dispose);
    await tester.pumpWidget(MaterialApp(
      home: DiagnosticsScreen(homeController: home, initialTab: initialTab),
    ));
    await tester.pumpAndSettle();
  }

  TabController controller(WidgetTester tester) =>
      DefaultTabController.of(tester.element(find.byType(TabBar)));

  testWidgets('iOS keeps URL Check and Speed Test and hides STUN', (tester) async {
    await pumpDiagnostics(tester,
        isIos: true, initialTab: DiagnosticsTab.urlCheck);

    expect(find.text('URL Check'), findsOneWidget);
    expect(find.text('Speed Test'), findsOneWidget);
    expect(find.text('STUN [UDP]'), findsNothing);
    expect(find.byType(StunTab), findsNothing);
    expect(find.byType(UrlCheckTab), findsOneWidget);
    expect(controller(tester).length, 2);

    await tester.tap(find.text('Speed Test'));
    await tester.pumpAndSettle();
    expect(controller(tester).index, 1);
    expect(find.byType(SpeedTestScreen), findsOneWidget);
    expect(stunCalls, isEmpty);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });

  testWidgets('iOS remaps an initial Speed Test tab after hiding STUN',
      (tester) async {
    await pumpDiagnostics(tester,
        isIos: true, initialTab: DiagnosticsTab.speedTest);

    expect(controller(tester).index, 1);
    expect(find.byType(SpeedTestScreen), findsOneWidget);
    expect(find.byType(StunTab), findsNothing);
    expect(stunCalls, isEmpty);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });

  testWidgets('iOS falls back to URL Check for an initial STUN tab',
      (tester) async {
    await pumpDiagnostics(tester,
        isIos: true, initialTab: DiagnosticsTab.stun);

    expect(controller(tester).index, 0);
    expect(find.byType(UrlCheckTab), findsOneWidget);
    expect(find.byType(StunTab), findsNothing);
    expect(stunCalls, isEmpty);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });

  testWidgets('Android retains STUN and its initial selection', (tester) async {
    await pumpDiagnostics(tester,
        isIos: false, initialTab: DiagnosticsTab.stun);

    expect(find.text('STUN [UDP]'), findsOneWidget);
    expect(controller(tester).length, 3);
    expect(controller(tester).index, 1);
    expect(find.byType(StunTab), findsOneWidget);
    expect(stunCalls, isEmpty);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });
}
