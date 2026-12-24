import 'package:eurocloud/core/theme/app_colors.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

enum ShortcutTint { mint, rose, amber, neutral }

@immutable
class QuickLinkShortcut {
  const QuickLinkShortcut({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.routePath,
    required this.icon,
    required this.tint,
    this.actionDescription = '',
  });

  final String id;
  final String title;
  final String subtitle;
  final String routePath;
  final IconData icon;
  final ShortcutTint tint;
  final String actionDescription;

  (Color bg, Color fg) resolveColors(AppThemeColors colors) {
    return switch (tint) {
      ShortcutTint.mint => (colors.primaryTint, colors.primary),
      ShortcutTint.rose => (colors.negativeTint, colors.negative),
      ShortcutTint.amber => (colors.infoTint, colors.info),
      ShortcutTint.neutral => (colors.positiveTint, colors.positive),
    };
  }
}

const List<QuickLinkShortcut> kInitialPinnedShortcuts = [
  QuickLinkShortcut(
    id: 'send-remit',
    title: 'Send Remit',
    subtitle: 'Instant wire',
    routePath: '/remittance/send',
    icon: LucideIcons.send,
    tint: ShortcutTint.mint,
    actionDescription: 'Dispatch cross-border remittance from Aleppo HQ.',
  ),
  QuickLinkShortcut(
    id: 'pay-out',
    title: 'Pay Out',
    subtitle: 'Cash & agent',
    routePath: '/remittance/payout-queue',
    icon: LucideIcons.arrowUpRight,
    tint: ShortcutTint.rose,
    actionDescription: 'Release branch cash payout or agent settlement.',
  ),
  QuickLinkShortcut(
    id: 'fx-adjust',
    title: 'FX Adjust',
    subtitle: 'Treasury swap',
    routePath: '/accounting/fx-adjustment',
    icon: LucideIcons.refreshCw,
    tint: ShortcutTint.amber,
    actionDescription: 'Rebalance multi-currency vault spreads & rates.',
  ),
  QuickLinkShortcut(
    id: 'income-pnl',
    title: 'Income P&L',
    subtitle: 'Daily margin',
    routePath: '/reports/income-statement',
    icon: LucideIcons.trendingUp,
    tint: ShortcutTint.neutral,
    actionDescription: 'Inspect daily commission and spread profit ledger.',
  ),
];

const List<QuickLinkShortcut> kInitialAvailableShortcuts = [
  QuickLinkShortcut(
    id: 'qr-pay',
    title: 'QR Payments',
    subtitle: 'Scan & POS settle',
    routePath: '/payments/qr',
    icon: LucideIcons.qrCode,
    tint: ShortcutTint.mint,
    actionDescription: 'Pay merchants or collect desk payments via QR code.',
  ),
  QuickLinkShortcut(
    id: 'iban-wire',
    title: 'IBAN Transfer',
    subtitle: 'SWIFT & SEPA wire',
    routePath: '/payments/iban',
    icon: LucideIcons.landmark,
    tint: ShortcutTint.amber,
    actionDescription: 'Dispatch cross-border IBAN bank wires.',
  ),
  QuickLinkShortcut(
    id: 'metals-fx',
    title: 'FX & Gold Trade',
    subtitle: 'Buy/Sell bullion & FX',
    routePath: '/fx/trade',
    icon: LucideIcons.coins,
    tint: ShortcutTint.neutral,
    actionDescription: 'Trade currencies and 24K gold/silver bullion live.',
  ),
  QuickLinkShortcut(
    id: 'coa-tree',
    title: 'Chart of Accounts',
    subtitle: 'GL tree & cost centers',
    routePath: '/coa/tree',
    icon: LucideIcons.bookOpen,
    tint: ShortcutTint.neutral,
    actionDescription: 'Browse hierarchical 4-level GL accounts.',
  ),
  QuickLinkShortcut(
    id: 'receipt-voucher',
    title: 'Receipt Voucher',
    subtitle: 'Inbound cash & bank',
    routePath: '/accounting/receipt-voucher',
    icon: LucideIcons.filePlus2,
    tint: ShortcutTint.mint,
    actionDescription: 'Record inbound cash or bank receipt voucher.',
  ),
  QuickLinkShortcut(
    id: 'payment-voucher',
    title: 'Payment Voucher',
    subtitle: 'Outbound disbursements',
    routePath: '/accounting/payment-voucher',
    icon: LucideIcons.fileMinus2,
    tint: ShortcutTint.rose,
    actionDescription: 'Issue outbound payment voucher.',
  ),
  QuickLinkShortcut(
    id: 'daily-voucher',
    title: 'Daily Voucher',
    subtitle: 'Batch journal entries',
    routePath: '/accounting/daily-voucher',
    icon: LucideIcons.clipboardList,
    tint: ShortcutTint.amber,
    actionDescription: 'Create balanced multi-line daily journal voucher.',
  ),
];
