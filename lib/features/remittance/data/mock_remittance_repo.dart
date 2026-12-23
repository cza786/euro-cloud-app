import 'package:eurocloud/features/remittance/data/remittance_model.dart';

class MockRemittanceRepo {
  static const List<RemittanceContact> initialSenders = [
    RemittanceContact(
      name: 'Khaled Omar Al-Halabi',
      phone: '+963 944 210 882',
    ),
    RemittanceContact(name: 'Zaid Al-Khatib', phone: '+963 933 412 509'),
    RemittanceContact(name: 'Mazen Haddad', phone: '+963 955 108 774'),
    RemittanceContact(name: 'Tariq Al-Mansour', phone: '+90 537 640 2219'),
  ];

  static const List<RemittanceContact> initialBeneficiaries = [
    RemittanceContact(
      name: 'Nourhan Sami Darwish',
      phone: '+90 532 881 4092',
    ),
    RemittanceContact(name: 'Rami Suleiman', phone: '+90 535 701 1140'),
    RemittanceContact(name: 'Laila Mansour', phone: '+49 176 441 8892'),
    RemittanceContact(name: 'Huda Al-Nasser', phone: '+971 50 482 1930'),
  ];

  static const List<PayoutQueueItem> initialPayoutQueue = [
    PayoutQueueItem(
      generalNo: 'EC2026-8849201',
      currencyCode: 'USD',
      flagEmoji: '🇺🇸',
      formattedAmount: r'$2,500.00',
      remainingAmount: 1500.0,
      totalPaidAmount: 1000.0,
      sender: 'Khaled Omar',
      beneficiary: 'Nourhan Darwish',
      beneficiaryPhone: '+90 532 881 4092',
      dateLabel: 'Dec 21 • 16:46',
      status: 'Ready',
    ),
    PayoutQueueItem(
      generalNo: 'EC2026-8849194',
      currencyCode: 'TRY',
      flagEmoji: '🇹🇷',
      formattedAmount: '₺42,800.00',
      remainingAmount: 42800.0,
      totalPaidAmount: 0,
      sender: 'Zaid Al-Khatib',
      beneficiary: 'Rami Suleiman',
      beneficiaryPhone: '+90 535 701 1140',
      dateLabel: 'Dec 21 • 14:18',
      status: 'Ready',
    ),
    PayoutQueueItem(
      generalNo: 'EC2026-8849180',
      currencyCode: 'EUR',
      flagEmoji: '🇪🇺',
      formattedAmount: '€1,450.00',
      remainingAmount: 1450.0,
      totalPaidAmount: 0,
      sender: 'Mazen Haddad',
      beneficiary: 'Laila Mansour',
      beneficiaryPhone: '+49 176 441 8892',
      dateLabel: 'Dec 21 • 11:05',
      status: 'Ready',
    ),
  ];

  static const List<MonitorOperationItem> initialMonitorItems = [
    MonitorOperationItem(
      generalNo: 'EC2026-8849210',
      status: 'Pending Approval',
      formattedAmount: r'$18,500.00',
      corridor: 'Istanbul Desk → Aleppo HQ',
      timestamp: 'Today • 16:38',
      mode: 'APPROVAL',
      flagWarning: 'Exceeds teller threshold',
    ),
    MonitorOperationItem(
      generalNo: 'EC2026-8849201',
      status: 'Ready to PayOut',
      formattedAmount: r'$2,500.00',
      corridor: 'Aleppo HQ → Bosphorus Desk',
      timestamp: 'Today • 15:12',
      mode: 'INCOMING',
    ),
    MonitorOperationItem(
      generalNo: 'EC2026-8849188',
      status: 'Paid',
      formattedAmount: '₺84,200.00',
      corridor: 'Gaziantep Hub → MAS Center',
      timestamp: 'Today • 12:40',
      mode: 'OUTGOING',
    ),
    MonitorOperationItem(
      generalNo: 'EC2026-8849172',
      status: 'Canceled',
      formattedAmount: '€920.00',
      corridor: 'Damascus Hub → EuroCloud Vault',
      timestamp: 'Today • 09:50',
      mode: 'DEPOSIT',
    ),
  ];
}
