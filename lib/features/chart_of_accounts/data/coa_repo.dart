import 'package:eurocloud/features/chart_of_accounts/data/coa_node_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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

class CoaTreeNotifier extends Notifier<List<CoaNode>> {
  @override
  List<CoaNode> build() => CoaRepo.initialTree;

  void addAccount({required String parentCode, required CoaNode newNode}) {
    bool inserted = false;

    List<CoaNode> insertInto(List<CoaNode> nodes) {
      return nodes.map((n) {
        if (n.code == parentCode) {
          inserted = true;
          final already = n.children.any((c) => c.code == newNode.code);
          return CoaNode(
            code: n.code,
            name: n.name,
            level: n.level,
            children: already ? n.children : [...n.children, newNode],
          );
        }
        if (n.children.isNotEmpty) {
          return CoaNode(
            code: n.code,
            name: n.name,
            level: n.level,
            children: insertInto(n.children),
          );
        }
        return n;
      }).toList();
    }

    final updated = insertInto(state);
    state = inserted ? updated : [...updated, newNode];
  }
}

final coaTreeProvider = NotifierProvider<CoaTreeNotifier, List<CoaNode>>(
  CoaTreeNotifier.new,
);
