import 'package:material_ui/material_ui.dart';

@immutable
class CoaNode {
  const CoaNode({
    required this.code,
    required this.name,
    required this.level,
    this.children = const [],
  });

  final String code;
  final String name;
  final int level; // 1..4
  final List<CoaNode> children;

  bool get hasChildren => children.isNotEmpty;
}
