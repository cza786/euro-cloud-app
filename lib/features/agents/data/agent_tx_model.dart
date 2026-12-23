import 'package:material_ui/material_ui.dart';

@immutable
class AgentTxItem {
  const AgentTxItem({
    required this.id,
    required this.date,
    required this.agentName,
    required this.route,
    required this.status,
    required this.formattedAmount,
  });

  final String id;
  final String date;
  final String agentName;
  final String route;
  final String status;
  final String formattedAmount;
}

const List<AgentTxItem> kMockAgentTransactions = [
  AgentTxItem(
    id: 'AG-2026-8841',
    date: '22 Dec 2026',
    agentName: 'Al-Noor Exchange Co.',
    route: 'Aleppo → Gaziantep',
    status: 'Settled',
    formattedAmount: r'$14,200.00',
  ),
  AgentTxItem(
    id: 'AG-2026-8836',
    date: '21 Dec 2026',
    agentName: 'Gaziantep Trade Desk',
    route: 'Gaziantep → Istanbul',
    status: 'In Transit',
    formattedAmount: r'$9,450.00',
  ),
  AgentTxItem(
    id: 'AG-2026-8829',
    date: '20 Dec 2026',
    agentName: 'Sham Treasury Agent',
    route: 'Damascus → Aleppo',
    status: 'Settled',
    formattedAmount: r'$22,000.00',
  ),
  AgentTxItem(
    id: 'AG-2026-8814',
    date: '19 Dec 2026',
    agentName: 'Al-Furat Logistics',
    route: 'Aleppo → Beirut',
    status: 'Hold',
    formattedAmount: r'$5,100.00',
  ),
  AgentTxItem(
    id: 'AG-2026-8802',
    date: '18 Dec 2026',
    agentName: 'Bosphorus Clearing Ltd.',
    route: 'Istanbul → Aleppo',
    status: 'Settled',
    formattedAmount: r'$11,750.00',
  ),
];
