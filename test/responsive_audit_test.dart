import 'package:eurocloud/app.dart';
import 'package:eurocloud/core/config/app_router.dart';
import 'package:eurocloud/features/auth/presentation/providers/active_account_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  const allRoutes = <String>[
    '/home',
    '/centers',
    '/wallets',
    '/exchange',
    '/profile',
    '/auth/add-account',
    '/payments/qr',
    '/payments/iban',
    '/fx/trade',
    '/dashboard/customize',
    '/dashboard/transactions',
    '/public/posts',
    '/public/exchange',
    '/remittance/send',
    '/remittance/payout-queue',
    '/remittance/payout-wizard/EC2026-8849201',
    '/remittance/monitor',
    '/remittance/incoming',
    '/remittance/outgoing',
    '/remittance/deposit',
    '/agents/transactions',
    '/accounting/adjustments',
    '/accounting/fx-adjustment',
    '/accounting/payment-voucher',
    '/accounting/receipt-voucher',
    '/accounting/daily-voucher',
    '/fx/cutting-valuation',
    '/reports/income-statement',
    '/reports/debtors-analysis',
    '/reports/ledger',
    '/reports/journal',
    '/reports/trial-balance',
    '/reports/cash-funds',
    '/reports/balance-sheet',
    '/coa/tree',
    '/coa/add',
    '/organization/currencies',
    '/organization/add-currency',
    '/organization/settings',
    '/organization/kyc',
    '/organization/security',
  ];

  Future<List<String>> auditViewport(
    WidgetTester tester,
    Size viewportSize,
  ) async {
    final errors = <String>[];
    final previousOnError = FlutterError.onError;
    FlutterError.onError = (details) {
      final full = details.toString();
      final match = RegExp(r'file:///E:/eurocloud/lib/[^\s)]+').firstMatch(full);
      final loc = match?.group(0)?.replaceFirst('file:///E:/eurocloud/', '') ?? 'unknown';
      final firstLine = details.exceptionAsString().split('\n').first;
      errors.add('$firstLine @ $loc');
    };

    try {
      tester.view.physicalSize = viewportSize;
      tester.view.devicePixelRatio = 1.0;

      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const EuroCloudApp(useGoogleFonts: false),
        ),
      );
      await tester.pumpAndSettle();

      // Check lock screen first
      if (errors.isNotEmpty) {
        errors[0] = '[/lock] ${errors[0]}';
      }

      container.read(activeAccountProvider.notifier).unlockSession();
      await tester.pumpAndSettle();

      final router = container.read(appRouterProvider);
      for (final route in allRoutes) {
        final beforeCount = errors.length;
        router.go(route);
        await tester.pumpAndSettle();
        for (var i = beforeCount; i < errors.length; i++) {
          errors[i] = '[$route] ${errors[i]}';
        }
      }
    } finally {
      FlutterError.onError = previousOnError;
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    }
    return errors;
  }

  testWidgets('Audit all routes at 360x780 mobile viewport', (tester) async {
    final errors = await auditViewport(tester, const Size(360, 780));
    expect(errors, isEmpty, reason: errors.join('\n---\n'));
  });

  testWidgets('Audit all routes at 320x640 compact mobile viewport', (
    tester,
  ) async {
    final errors = await auditViewport(tester, const Size(320, 640));
    expect(errors, isEmpty, reason: errors.join('\n---\n'));
  });
}
