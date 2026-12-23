import 'package:material_ui/material_ui.dart';

@immutable
class BranchCenter {
  const BranchCenter({
    required this.id,
    required this.name,
    required this.arabicName,
    required this.region,
    required this.location,
    required this.phone,
    required this.isOnline,
  });

  final String id;
  final String name;
  final String arabicName;
  final String region; // 'syria' or 'turkey'
  final String location;
  final String phone;
  final bool isOnline;
}

const List<BranchCenter> kMockCenters = [
  BranchCenter(
    id: 'mas',
    name: 'MAS CENTER',
    arabicName: 'الشام ادلب',
    region: 'syria',
    location: 'Idlib • Al-Thawra St.',
    phone: '+90 538 412 8890',
    isOnline: true,
  ),
  BranchCenter(
    id: 'alnoor',
    name: 'AL-NOOR EXCHANGE',
    arabicName: 'دمشق - الحريقة',
    region: 'syria',
    location: 'Damascus • Al-Hariqa Souq',
    phone: '+963 11 224 9104',
    isOnline: true,
  ),
  BranchCenter(
    id: 'bosphorus',
    name: 'BOSPHORUS DESK',
    arabicName: 'إسطنبول - الفاتح',
    region: 'turkey',
    location: 'Istanbul • Fatih District',
    phone: '+90 212 534 7721',
    isOnline: true,
  ),
  BranchCenter(
    id: 'gaziantep',
    name: 'GAZIANTEP HUB',
    arabicName: 'غازي عنتاب - المركز',
    region: 'turkey',
    location: 'Gaziantep • Şahinbey',
    phone: '+90 342 218 4409',
    isOnline: false,
  ),
];
