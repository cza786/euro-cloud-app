import 'package:eurocloud/features/accounting/presentation/screens/payment_voucher_screen.dart';
import 'package:material_ui/material_ui.dart';

/// Receipt Voucher Wizard route entry (defaults to Receipt Voucher mode).
class ReceiptVoucherScreen extends StatelessWidget {
  const ReceiptVoucherScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PaymentVoucherScreen(initialReceiptMode: true);
  }
}
