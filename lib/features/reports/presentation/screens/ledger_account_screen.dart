import 'package:eurocloud/features/reports/presentation/screens/debtors_analysis_screen.dart';
import 'package:material_ui/material_ui.dart';

/// Direct Ledger Account Statement route entry (Level 3 statement view).
class LedgerAccountScreen extends StatelessWidget {
  const LedgerAccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DebtorsAnalysisScreen(initialLevel: 3);
  }
}
