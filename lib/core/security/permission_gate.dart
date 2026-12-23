import 'package:eurocloud/core/security/rbac_permissions.dart';
import 'package:material_ui/material_ui.dart';

/// Hides or locks UI elements when the active user's role lacks [permission].
class PermissionGate extends StatelessWidget {
  const PermissionGate({
    required this.role,
    required this.permission,
    required this.child,
    super.key,
    this.lockedFallback,
    this.hideWhenDenied = false,
  });

  final ErpRole role;
  final String permission;
  final Widget child;
  final Widget? lockedFallback;
  final bool hideWhenDenied;

  @override
  Widget build(BuildContext context) {
    final allowed = RbacPolicy.hasPermission(role, permission);
    if (allowed) return child;
    if (hideWhenDenied) return const SizedBox.shrink();
    if (lockedFallback != null) return lockedFallback!;

    return Opacity(opacity: 0.45, child: AbsorbPointer(child: child));
  }
}
