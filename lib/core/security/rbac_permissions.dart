/// Fine-grained RBAC permissions across EuroCloud ERP modules.
abstract final class RbacPermission {
  static const String viewDashboard = 'dashboard.view';
  static const String customizeDashboard = 'dashboard.customize';
  static const String sendRemittance = 'remittance.send';
  static const String approveRemittance = 'remittance.approve';
  static const String payoutRemittance = 'remittance.payout';
  static const String createVoucher = 'accounting.voucher.create';
  static const String fxAdjustment = 'accounting.fx_adjust';
  static const String cuttingValuation = 'fx.cutting_valuation';
  static const String viewReports = 'reports.view';
  static const String viewConfidentialAccounts = 'coa.secret_degree';
  static const String manageChartOfAccounts = 'coa.manage';
  static const String manageCurrencies = 'org.currencies.manage';
  static const String manageSettings = 'org.settings.manage';
}

enum ErpRole {
  branchManager('Branch Manager', 3),
  treasuryLead('Treasury Lead', 3),
  fxSupervisor('FX Supervisor', 2),
  teller('Desk Teller', 1);

  const ErpRole(this.label, this.secretDegreeClearance);

  final String label;
  final int secretDegreeClearance;

  static ErpRole fromLabel(String label) {
    return ErpRole.values.firstWhere(
      (role) => role.label.toLowerCase() == label.toLowerCase(),
      orElse: () => ErpRole.teller,
    );
  }
}

/// Role-to-permission matrix governing UI visibility and route guards.
abstract final class RbacPolicy {
  static const Map<ErpRole, Set<String>> rolePermissions = {
    ErpRole.branchManager: {
      RbacPermission.viewDashboard,
      RbacPermission.customizeDashboard,
      RbacPermission.sendRemittance,
      RbacPermission.approveRemittance,
      RbacPermission.payoutRemittance,
      RbacPermission.createVoucher,
      RbacPermission.fxAdjustment,
      RbacPermission.cuttingValuation,
      RbacPermission.viewReports,
      RbacPermission.viewConfidentialAccounts,
      RbacPermission.manageChartOfAccounts,
      RbacPermission.manageCurrencies,
      RbacPermission.manageSettings,
    },
    ErpRole.treasuryLead: {
      RbacPermission.viewDashboard,
      RbacPermission.customizeDashboard,
      RbacPermission.sendRemittance,
      RbacPermission.approveRemittance,
      RbacPermission.payoutRemittance,
      RbacPermission.createVoucher,
      RbacPermission.fxAdjustment,
      RbacPermission.cuttingValuation,
      RbacPermission.viewReports,
      RbacPermission.viewConfidentialAccounts,
      RbacPermission.manageCurrencies,
    },
    ErpRole.fxSupervisor: {
      RbacPermission.viewDashboard,
      RbacPermission.sendRemittance,
      RbacPermission.payoutRemittance,
      RbacPermission.fxAdjustment,
      RbacPermission.cuttingValuation,
      RbacPermission.viewReports,
    },
    ErpRole.teller: {
      RbacPermission.viewDashboard,
      RbacPermission.sendRemittance,
      RbacPermission.payoutRemittance,
    },
  };

  static bool hasPermission(ErpRole role, String permission) {
    return rolePermissions[role]?.contains(permission) ?? false;
  }
}
