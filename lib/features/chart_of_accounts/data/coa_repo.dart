import 'package:eurocloud/features/chart_of_accounts/data/coa_node_model.dart';

class CoaRepo {
  static const List<CoaNode> initialTree = [
    CoaNode(
      code: '10',
      name: 'Assets',
      level: 1,
      children: [
        CoaNode(
          code: '101',
          name: 'Current Assets',
          level: 2,
          children: [
            CoaNode(
              code: '10101',
              name: 'Cash & Vaults',
              level: 3,
              children: [
                CoaNode(code: '10101001', name: 'Aleppo Cashbox USD', level: 4),
                CoaNode(code: '10101002', name: 'Damascus Vault USD', level: 4),
              ],
            ),
            CoaNode(
              code: '10102',
              name: 'Debtors & Agents',
              level: 3,
              children: [
                CoaNode(
                  code: '10102001',
                  name: 'Al-Noor Exchange Co.',
                  level: 4,
                ),
              ],
            ),
          ],
        ),
      ],
    ),
    CoaNode(
      code: '20',
      name: 'Liabilities',
      level: 1,
      children: [
        CoaNode(
          code: '201',
          name: 'Payables & Settlements',
          level: 2,
          children: [CoaNode(code: '20101', name: 'Agent Payables', level: 3)],
        ),
      ],
    ),
    CoaNode(
      code: '40',
      name: 'Revenues & Commissions',
      level: 1,
      children: [
        CoaNode(code: '413', name: 'Remittance Commissions', level: 2),
      ],
    ),
  ];
}
