import 'package:eurocloud/core/theme/motion_tokens.dart';
import 'package:eurocloud/core/widgets/alabaster_card.dart';
import 'package:eurocloud/core/widgets/alabaster_header.dart';
import 'package:eurocloud/features/remittance/data/kyc_model.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Beneficiary KYC identity form matching `remittance_payout_wizard_alabaster`.
class KycIdForm extends StatelessWidget {
  const KycIdForm({required this.kyc, required this.onChanged, super.key});

  final KycDetails kyc;
  final ValueChanged<KycDetails> onChanged;

  @override
  Widget build(BuildContext context) {
    return AlabasterCard(
      child: Column(
        children: [
          DropdownButtonFormField<String>(
            initialValue: kyc.identityType,
            decoration: const InputDecoration(labelText: 'Identity Type'),
            items: kIdentityTypes
                .map((type) => DropdownMenuItem(value: type, child: Text(type)))
                .toList(),
            onChanged: (v) {
              if (v != null) onChanged(kyc.copyWith(identityType: v));
            },
          ),
          const SizedBox(height: AppSpacing.md),
          TextFormField(
            initialValue: kyc.identityNumber,
            decoration: InputDecoration(
              labelText: 'Identity No.',
              suffixIcon: IconButton(
                onPressed: () =>
                    showAlabasterToast(context, 'ID Camera Scan ready'),
                icon: const Icon(LucideIcons.camera, size: 18),
              ),
            ),
            onChanged: (v) => onChanged(kyc.copyWith(identityNumber: v)),
          ),
          const SizedBox(height: AppSpacing.md),
          TextFormField(
            initialValue: kyc.beneficiaryName,
            decoration: const InputDecoration(labelText: 'Beneficiary Name'),
            onChanged: (v) => onChanged(kyc.copyWith(beneficiaryName: v)),
          ),
          const SizedBox(height: AppSpacing.md),
          TextFormField(
            initialValue: kyc.address,
            decoration: const InputDecoration(labelText: 'Address'),
            onChanged: (v) => onChanged(kyc.copyWith(address: v)),
          ),
          const SizedBox(height: AppSpacing.md),
          TextFormField(
            initialValue: kyc.phone,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(labelText: 'Phone'),
            onChanged: (v) => onChanged(kyc.copyWith(phone: v)),
          ),
        ],
      ),
    );
  }
}
