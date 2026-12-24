import 'package:eurocloud/app.dart';
import 'package:eurocloud/core/theme/app_colors.dart';
import 'package:eurocloud/features/accounting/presentation/providers/accounting_engine_provider.dart';
import 'package:eurocloud/features/accounting/presentation/screens/adjustment_screen.dart';
import 'package:eurocloud/features/accounting/presentation/screens/adjustments_list_screen.dart';
import 'package:eurocloud/features/auth/presentation/providers/active_account_provider.dart';
import 'package:eurocloud/features/dashboard/presentation/screens/last_user_transactions_screen.dart';
import 'package:eurocloud/features/fx_rates/presentation/screens/currency_metal_trade_screen.dart';
import 'package:eurocloud/features/payments/domain/iban_validator.dart';
import 'package:eurocloud/features/payments/presentation/screens/qr_payment_screen.dart';
import 'package:eurocloud/features/remittance/presentation/providers/payout_queue_provider.dart';
import 'package:eurocloud/features/remittance/presentation/screens/remittance_deposit_screen.dart';
import 'package:eurocloud/features/remittance/presentation/screens/send_remittance_screen.dart';
import 'package:eurocloud/features/reports/presentation/screens/cash_funds_report_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Future<ProviderContainer> pumpEuroCloudApp(WidgetTester tester) async {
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
    return container;
  }

  testWidgets('PIN lock screen unlocks with demo PIN 123456 to Dashboard', (
    tester,
  ) async {
    await pumpEuroCloudApp(tester);

    expect(find.text('EUROCLOUD'), findsOneWidget);
    expect(find.byKey(const Key('account-selector-pill')), findsOneWidget);

    await tester.tap(find.text('1'));
    await tester.pumpAndSettle();

    final filledDot = tester
        .widgetList<AnimatedContainer>(find.byType(AnimatedContainer))
        .firstWhere((c) {
          final d = c.decoration;
          return d is BoxDecoration &&
              d.shape == BoxShape.circle &&
              d.color == AppColors.electricViolet;
        });
    expect(
      (filledDot.decoration! as BoxDecoration).color,
      AppColors.electricViolet,
    );

    for (final digit in ['2', '3', '4', '5', '6']) {
      await tester.tap(find.text(digit));
      await tester.pump();
    }
    await tester.pumpAndSettle();

    expect(find.text('USD Primary Vault'), findsOneWidget);
    expect(find.text('Quick Actions'), findsOneWidget);
    expect(find.text('Recent Transactions'), findsOneWidget);
  });

  testWidgets(
    'Bottom dock switches across Centers, Wallets, Exchange, and Home',
    (tester) async {
      final container = await pumpEuroCloudApp(tester);
      container.read(activeAccountProvider.notifier).unlockSession();
      await tester.pumpAndSettle();

      expect(
        tester.widget<Icon>(find.byIcon(LucideIcons.house)).color,
        Colors.white,
      );

      await tester.tap(find.text('Centers'));
      await tester.pumpAndSettle();
      expect(find.text('Centers Directory'), findsOneWidget);
      expect(find.text('MAS CENTER'), findsOneWidget);
      expect(
        tester.widget<Icon>(find.byIcon(LucideIcons.landmark)).color,
        Colors.white,
      );

      await tester.tap(find.text('Wallets'));
      await tester.pumpAndSettle();
      expect(find.text('Currency Manager'), findsOneWidget);
      expect(find.text('US Dollar'), findsOneWidget);
      expect(
        tester.widget<Icon>(find.byIcon(LucideIcons.wallet)).color,
        Colors.white,
      );

      await tester.tap(find.text('Exchange'));
      await tester.pumpAndSettle();
      expect(find.text('Bulletin Prices'), findsOneWidget);
      expect(find.text('USD/TRY'), findsOneWidget);
      expect(
        tester.widget<Icon>(find.byIcon(LucideIcons.arrowLeftRight)).color,
        Colors.white,
      );

      await tester.tap(find.text('Home'));
      await tester.pumpAndSettle();
      expect(find.text('USD Primary Vault'), findsOneWidget);
      expect(
        tester.widget<Icon>(find.byIcon(LucideIcons.house)).color,
        Colors.white,
      );
    },
  );

  testWidgets(
    'Send Remittance 3-step wizard advances from Details to Receipt',
    (tester) async {
      final prefs = await SharedPreferences.getInstance();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
          child: const MaterialApp(home: SendRemittanceScreen()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Receipt Remittance'), findsOneWidget);
      expect(find.text(r'$2,515.00'), findsOneWidget);

      // Step through Info -> People -> Pay-In -> Routing -> Review -> Receipt
      for (var i = 0; i < 4; i++) {
        await tester.tap(find.text('Continue →'));
        await tester.pumpAndSettle();
      }
      expect(find.text('Review Transfer'), findsOneWidget);

      await tester.tap(find.textContaining('Confirm & Save Transfer'));
      await tester.pumpAndSettle();

      expect(find.text('Transfer Dispatched'), findsOneWidget);
      expect(find.text('EC2026-8849201'), findsOneWidget);
    },
  );

  testWidgets('Theme polarity and Arabic RTL switching update app state', (
    tester,
  ) async {
    final container = await pumpEuroCloudApp(tester);

    await container
        .read(activeAccountProvider.notifier)
        .setThemeMode(ThemeMode.dark);
    await container
        .read(activeAccountProvider.notifier)
        .setLanguage(AppLanguage.arabic);
    await tester.pumpAndSettle();

    final materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(materialApp.themeMode, ThemeMode.dark);
    expect(materialApp.locale, const Locale('ar'));
    expect(
      Directionality.of(tester.element(find.byType(Scaffold).first)),
      TextDirection.rtl,
    );
  });

  testWidgets('Remittance Deposit 3-step wizard posts deposit', (tester) async {
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: const MaterialApp(home: RemittanceDepositScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Remittance Deposit'), findsOneWidget);
    await tester.tap(find.text('Continue →'));
    await tester.pumpAndSettle();
    expect(find.text('Confirm Deposit'), findsOneWidget);

    await tester.tap(find.text('Post Remittance Deposit'));
    await tester.pumpAndSettle();
    expect(find.text('Remittance Deposited'), findsOneWidget);
  });

  testWidgets(
    'Cash Funds, Adjustments List, and Last User Transactions render cleanly',
    (tester) async {
      final prefs = await SharedPreferences.getInstance();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
          child: const MaterialApp(home: CashFundsReportScreen()),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Cash Funds'), findsOneWidget);
      expect(find.text('Aleppo Cashbox USD'), findsOneWidget);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
          child: const MaterialApp(home: AdjustmentsListScreen()),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Adjustment'), findsOneWidget);
      expect(find.text('FX-2026-0231'), findsOneWidget);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
          child: const MaterialApp(home: LastUserTransactionsScreen()),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Last User Transactions'), findsOneWidget);
      await tester.tap(find.text('SWIFT Settlement'));
      await tester.pumpAndSettle();
      expect(find.text('Open in Journal'), findsOneWidget);
    },
  );

  testWidgets(
    'Quick Actions navigate directly to related forms without popup sheet',
    (tester) async {
      final container = await pumpEuroCloudApp(tester);
      container.read(activeAccountProvider.notifier).unlockSession();
      await tester.pumpAndSettle();

      await tester.tap(find.text('Send Remit'));
      await tester.pumpAndSettle();
      expect(find.text('EXECUTIVE ACTION'), findsNothing);
      expect(find.text('Proceed'), findsNothing);
      expect(find.text('Receipt Remittance'), findsOneWidget);

      await tester.tap(find.byIcon(LucideIcons.arrowLeft));
      await tester.pumpAndSettle();

      await tester.drag(find.byType(ListView).first, const Offset(0, -200));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Pay Out'));
      await tester.pumpAndSettle();
      expect(find.text('EXECUTIVE ACTION'), findsNothing);
      expect(find.text('Payout Queue'), findsOneWidget);

      await tester.tap(find.byIcon(LucideIcons.arrowLeft));
      await tester.pumpAndSettle();

      await tester.drag(find.byType(ListView).first, const Offset(0, -250));
      await tester.pumpAndSettle();
      await tester.tap(find.text('FX Adjust'));
      await tester.pumpAndSettle();
      expect(find.text('EXECUTIVE ACTION'), findsNothing);
      expect(find.text('FX Adjustment'), findsOneWidget);
    },
  );

  testWidgets(
    'Send Remittance People tab uses dropdowns for existing Sender and Beneficiary',
    (tester) async {
      final prefs = await SharedPreferences.getInstance();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
          child: const MaterialApp(home: SendRemittanceScreen()),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('People'));
      await tester.pumpAndSettle();

      expect(find.text('Select Sender'), findsOneWidget);
      expect(find.text('Select Beneficiary'), findsOneWidget);

      await tester.tap(find.textContaining('Khaled Omar Al-Halabi').first);
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining('Zaid Al-Khatib').last);
      await tester.pumpAndSettle();
      expect(find.textContaining('Zaid Al-Khatib'), findsOneWidget);

      await tester.tap(find.textContaining('Nourhan Sami Darwish').first);
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining('Rami Suleiman').last);
      await tester.pumpAndSettle();
      expect(find.textContaining('Rami Suleiman'), findsOneWidget);
    },
  );

  testWidgets(
    'FX Adjustment uses dropdowns for From Account and Contra Account',
    (tester) async {
      final prefs = await SharedPreferences.getInstance();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
          child: const MaterialApp(home: AdjustmentScreen()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('From Account'), findsOneWidget);
      expect(find.text('Contra Account'), findsOneWidget);

      await tester.tap(find.text('Aleppo HQ — USD Vault').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Damascus Hub — SYP Reserve').last);
      await tester.pumpAndSettle();
      expect(find.text('Damascus Hub — SYP Reserve'), findsOneWidget);

      await tester.tap(find.text('Istanbul Desk — TRY Cashbox').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Gaziantep Desk — EUR Vault').last);
      await tester.pumpAndSettle();
      expect(find.text('Gaziantep Desk — EUR Vault'), findsOneWidget);
    },
  );

  test('IbanValidator verifies valid and invalid IBANs', () {
    expect(IbanValidator.validate('DE89 3704 0044 0532 0130 00'), isNull);
    expect(IbanValidator.validate('TR33 0006 1005 1978 6457 8413 26'), isNull);
    expect(IbanValidator.validate('DE89 3704 0044 0532 0130 99'), isNotNull);
    expect(IbanValidator.validate('TR123'), isNotNull);
  });

  testWidgets(
    'QR Payment & Precious Metals Trade update AccountingEngine state',
    (tester) async {
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(home: QrPaymentScreen()),
        ),
      );
      await tester.pumpAndSettle();

      final initialTxCount = container
          .read(accountingEngineProvider)
          .recentTransactions
          .length;
      await tester.drag(find.byType(ListView).first, const Offset(0, -300));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Pay & Post to Ledger'));
      await tester.pumpAndSettle();

      expect(find.text('QR Payment Complete'), findsOneWidget);
      expect(
        container.read(accountingEngineProvider).recentTransactions.length,
        initialTxCount + 1,
      );

      // Precious Metals Trade
      final initialAdjCount = container
          .read(accountingEngineProvider)
          .adjustments
          .length;
      final initialXauInflow = container
          .read(accountingEngineProvider)
          .vaults
          .firstWhere((v) => v.currencyCode == 'XAU')
          .inflows;

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            key: Key('trade_test_app'),
            home: CurrencyMetalTradeScreen(initialPair: 'XAU/USD'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Precious Metal'), findsOneWidget);
      container.read(activeAccountProvider.notifier).setMfaEnabled(false);
      await tester.pumpAndSettle();

      await tester.drag(find.byType(ListView).first, const Offset(0, -300));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Buy XAU Now'));
      await tester.pumpAndSettle();

      expect(
        container.read(accountingEngineProvider).adjustments.length,
        initialAdjCount + 1,
      );
      expect(
        container
            .read(accountingEngineProvider)
            .vaults
            .firstWhere((v) => v.currencyCode == 'XAU')
            .inflows,
        greaterThan(initialXauInflow),
      );
      expect(
        container.read(payoutQueueProvider).payoutQueue.isNotEmpty,
        isTrue,
      );
    },
  );
}
