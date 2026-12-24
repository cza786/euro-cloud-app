import 'package:eurocloud/core/security/rbac_permissions.dart';
import 'package:eurocloud/core/widgets/floating_bottom_dock.dart';
import 'package:eurocloud/features/accounting/presentation/screens/adjustment_screen.dart';
import 'package:eurocloud/features/accounting/presentation/screens/adjustments_list_screen.dart';
import 'package:eurocloud/features/accounting/presentation/screens/daily_voucher_screen.dart';
import 'package:eurocloud/features/accounting/presentation/screens/payment_voucher_screen.dart';
import 'package:eurocloud/features/accounting/presentation/screens/receipt_voucher_screen.dart';
import 'package:eurocloud/features/agents/presentation/screens/agent_transactions_screen.dart';
import 'package:eurocloud/features/auth/presentation/providers/active_account_provider.dart';
import 'package:eurocloud/features/auth/presentation/screens/add_account_screen.dart';
import 'package:eurocloud/features/auth/presentation/screens/pin_lock_screen.dart';
import 'package:eurocloud/features/auth/presentation/screens/profile_screen.dart';
import 'package:eurocloud/features/chart_of_accounts/presentation/screens/coa_tree_screen.dart';
import 'package:eurocloud/features/chart_of_accounts/presentation/screens/create_account_wizard_screen.dart';
import 'package:eurocloud/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:eurocloud/features/dashboard/presentation/screens/last_user_transactions_screen.dart';
import 'package:eurocloud/features/dashboard/presentation/screens/quick_links_config_screen.dart';
import 'package:eurocloud/features/fx_rates/presentation/screens/bulletin_prices_screen.dart';
import 'package:eurocloud/features/fx_rates/presentation/screens/currency_metal_trade_screen.dart';
import 'package:eurocloud/features/fx_rates/presentation/screens/cutting_valuation_screen.dart';
import 'package:eurocloud/features/organization/presentation/screens/add_currency_screen.dart';
import 'package:eurocloud/features/organization/presentation/screens/currency_manager_screen.dart';
import 'package:eurocloud/features/organization/presentation/screens/kyc_settings_screen.dart';
import 'package:eurocloud/features/organization/presentation/screens/security_info_screen.dart';
import 'package:eurocloud/features/organization/presentation/screens/settings_screen.dart';
import 'package:eurocloud/features/payments/presentation/screens/iban_transfer_screen.dart';
import 'package:eurocloud/features/payments/presentation/screens/qr_payment_screen.dart';
import 'package:eurocloud/features/public_hub/presentation/screens/centers_screen.dart';
import 'package:eurocloud/features/public_hub/presentation/screens/posts_screen.dart';
import 'package:eurocloud/features/public_hub/presentation/screens/public_exchange_screen.dart';
import 'package:eurocloud/features/remittance/presentation/screens/operations_monitor_screen.dart';
import 'package:eurocloud/features/remittance/presentation/screens/payout_queue_screen.dart';
import 'package:eurocloud/features/remittance/presentation/screens/payout_wizard_screen.dart';
import 'package:eurocloud/features/remittance/presentation/screens/remittance_deposit_screen.dart';
import 'package:eurocloud/features/remittance/presentation/screens/send_remittance_screen.dart';
import 'package:eurocloud/features/reports/presentation/screens/balance_sheet_screen.dart';
import 'package:eurocloud/features/reports/presentation/screens/cash_funds_report_screen.dart';
import 'package:eurocloud/features/reports/presentation/screens/debtors_analysis_screen.dart';
import 'package:eurocloud/features/reports/presentation/screens/income_statement_screen.dart';
import 'package:eurocloud/features/reports/presentation/screens/journal_screen.dart';
import 'package:eurocloud/features/reports/presentation/screens/ledger_account_screen.dart';
import 'package:eurocloud/features/reports/presentation/screens/trial_balance_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class _RouterRefreshNotifier extends ChangeNotifier {
  void refresh() => notifyListeners();
}

final _rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');
final _shellNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'shell');

const Map<String, String> _routePermissions = {
  '/dashboard/customize': RbacPermission.customizeDashboard,
  '/accounting/fx-adjustment': RbacPermission.fxAdjustment,
  '/fx/cutting-valuation': RbacPermission.cuttingValuation,
  '/coa/add': RbacPermission.manageChartOfAccounts,
  '/organization/add-currency': RbacPermission.manageCurrencies,
};

final appRouterProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = _RouterRefreshNotifier();

  ref.listen<bool>(
    activeAccountProvider.select((s) => s.isUnlocked),
    (_, _) => refreshNotifier.refresh(),
  );

  ref.onDispose(refreshNotifier.dispose);

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/lock',
    refreshListenable: refreshNotifier,
    redirect: (context, state) {
      final account = ref.read(activeAccountProvider);
      final location = state.matchedLocation;

      if (!account.isUnlocked && location != '/lock') {
        return '/lock';
      }
      if (account.isUnlocked && location == '/lock') {
        return '/home';
      }

      final requiredPermission = _routePermissions[location];
      if (requiredPermission != null &&
          !RbacPolicy.hasPermission(account.activeRole, requiredPermission)) {
        return '/home';
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/lock',
        builder: (context, state) => const PinLockScreen(),
      ),
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) => MainShellScaffold(
          currentLocation: state.matchedLocation,
          child: child,
        ),
        routes: [
          GoRoute(
            path: '/centers',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: CentersScreen()),
          ),
          GoRoute(
            path: '/home',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: DashboardScreen()),
          ),
          GoRoute(
            path: '/wallets',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: CurrencyManagerScreen()),
          ),
          GoRoute(
            path: '/exchange',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: BulletinPricesScreen()),
          ),
        ],
      ),
      GoRoute(
        path: '/profile',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: '/auth/add-account',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const AddAccountScreen(),
      ),
      GoRoute(
        path: '/payments/qr',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const QrPaymentScreen(),
      ),
      GoRoute(
        path: '/payments/iban',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const IbanTransferScreen(),
      ),
      GoRoute(
        path: '/fx/trade',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const CurrencyMetalTradeScreen(),
      ),
      GoRoute(
        path: '/dashboard/customize',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const QuickLinksConfigScreen(),
      ),
      GoRoute(
        path: '/dashboard/transactions',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const LastUserTransactionsScreen(),
      ),
      GoRoute(
        path: '/public/posts',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const PostsScreen(),
      ),
      GoRoute(
        path: '/public/exchange',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const PublicExchangeScreen(),
      ),
      GoRoute(
        path: '/remittance/send',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const SendRemittanceScreen(),
      ),
      GoRoute(
        path: '/remittance/payout-queue',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const PayoutQueueScreen(),
      ),
      GoRoute(
        path: '/remittance/payout-wizard/:generalNo',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => PayoutWizardScreen(
          generalNo: state.pathParameters['generalNo'] ?? 'EC2026-8849201',
        ),
      ),
      GoRoute(
        path: '/remittance/monitor',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) =>
            const OperationsMonitorScreen(initialMode: 'Approval'),
      ),
      GoRoute(
        path: '/remittance/incoming',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) =>
            const OperationsMonitorScreen(initialMode: 'Incoming'),
      ),
      GoRoute(
        path: '/remittance/outgoing',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) =>
            const OperationsMonitorScreen(initialMode: 'Outgoing'),
      ),
      GoRoute(
        path: '/remittance/deposit',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const RemittanceDepositScreen(),
      ),
      GoRoute(
        path: '/agents/transactions',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const AgentTransactionsScreen(),
      ),
      GoRoute(
        path: '/accounting/adjustments',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const AdjustmentsListScreen(),
      ),
      GoRoute(
        path: '/accounting/fx-adjustment',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const AdjustmentScreen(),
      ),
      GoRoute(
        path: '/accounting/payment-voucher',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const PaymentVoucherScreen(),
      ),
      GoRoute(
        path: '/accounting/receipt-voucher',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const ReceiptVoucherScreen(),
      ),
      GoRoute(
        path: '/accounting/daily-voucher',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const DailyVoucherScreen(),
      ),
      GoRoute(
        path: '/fx/cutting-valuation',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const CuttingValuationScreen(),
      ),
      GoRoute(
        path: '/reports/income-statement',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const IncomeStatementScreen(),
      ),
      GoRoute(
        path: '/reports/debtors-analysis',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const DebtorsAnalysisScreen(),
      ),
      GoRoute(
        path: '/reports/ledger',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const LedgerAccountScreen(),
      ),
      GoRoute(
        path: '/reports/journal',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const JournalScreen(),
      ),
      GoRoute(
        path: '/reports/trial-balance',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const TrialBalanceScreen(),
      ),
      GoRoute(
        path: '/reports/cash-funds',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const CashFundsReportScreen(),
      ),
      GoRoute(
        path: '/reports/balance-sheet',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const BalanceSheetScreen(),
      ),
      GoRoute(
        path: '/coa/tree',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const CoaTreeScreen(),
      ),
      GoRoute(
        path: '/coa/add',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const CreateAccountWizardScreen(),
      ),
      GoRoute(
        path: '/organization/currencies',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const CurrencyManagerScreen(),
      ),
      GoRoute(
        path: '/organization/add-currency',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const AddCurrencyScreen(),
      ),
      GoRoute(
        path: '/organization/settings',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: '/organization/kyc',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const KycSettingsScreen(),
      ),
      GoRoute(
        path: '/organization/security',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const SecurityInfoScreen(),
      ),
    ],
  );
});
