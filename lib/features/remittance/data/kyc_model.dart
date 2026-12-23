import 'package:material_ui/material_ui.dart';

const List<String> kIdentityTypes = [
  'National No',
  'Passport No',
  'Residence Card',
  'Family Card',
  'Military Card',
  'License No',
  'Refugee ID',
];

@immutable
class KycDetails {
  const KycDetails({
    this.identityType = 'National No',
    this.identityNumber = '01049281736',
    this.beneficiaryName = 'Nourhan Sami Darwish',
    this.address = 'Fatih, Akşemsettin Mah. No. 14',
    this.phone = '+90 532 881 4092',
  });

  final String identityType;
  final String identityNumber;
  final String beneficiaryName;
  final String address;
  final String phone;

  KycDetails copyWith({
    String? identityType,
    String? identityNumber,
    String? beneficiaryName,
    String? address,
    String? phone,
  }) {
    return KycDetails(
      identityType: identityType ?? this.identityType,
      identityNumber: identityNumber ?? this.identityNumber,
      beneficiaryName: beneficiaryName ?? this.beneficiaryName,
      address: address ?? this.address,
      phone: phone ?? this.phone,
    );
  }
}
