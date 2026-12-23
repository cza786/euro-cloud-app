import 'package:eurocloud/features/fx_rates/presentation/screens/bulletin_prices_screen.dart';
import 'package:material_ui/material_ui.dart';

/// Public Bulletin exchange screen wrapper (defaults to Public mode).
class PublicExchangeScreen extends StatelessWidget {
  const PublicExchangeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: BulletinPricesScreen(initialBranchMode: false),
    );
  }
}
