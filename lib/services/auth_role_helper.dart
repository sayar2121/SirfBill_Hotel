class AuthRoleHelper {
  static bool isRoleAuthorizedForModule(
    String role,
    String moduleTitle, {
    String? username,
    String? name,
  }) {
    final r = role.trim().toUpperCase();
    final m = moduleTitle.toLowerCase();
    final u = (username ?? '').toLowerCase();

    if (r == 'ADMIN' ||
        r == 'HOTEL_ADMIN' ||
        r == 'ORG_ADMIN' ||
        r == 'OWNER' ||
        r == 'SUPER_ADMIN' ||
        r == 'SUPERADMIN') {
      return true;
    }

    if (m.contains('admin') || m.contains('owner')) {
      return false;
    }

    final isInventoryUser = u.contains('_inv') || u.startsWith('inv_') || u.contains('inventory') || u.contains('stock');
    final isPosUser = u.contains('_pos') || u.startsWith('pos_') || u.contains('cashier') || u.contains('billing');
    final isKitchenUser = u.contains('_kds') || u.startsWith('kds_') || u.contains('_kitchen') || u.startsWith('kitchen_') || u.contains('chef');
    final isWaiterUser = u.contains('_waiter') || u.startsWith('waiter_') || u.contains('captain') || u.contains('server');
    final isCrmUser = u.contains('_crm') || u.startsWith('crm_') || u.contains('report') || u.contains('loyalty');

    if (m.contains('front') || m.contains('reception')) {
      return r == 'RECEPTION' ||
          r == 'FRONT_DESK' ||
          r == 'FRONTDESK' ||
          r == 'BUILDING_MANAGER' ||
          r == 'MANAGER' ||
          r == 'STAFF';
    } else if (m.contains('housekeeping') || m.contains('hk')) {
      return r == 'HOUSEKEEPING' ||
          r == 'HK' ||
          r == 'BUILDING_MANAGER' ||
          r == 'MANAGER' ||
          r == 'STAFF';
    } else if (m.contains('account') || m.contains('finance')) {
      return r == 'ACCOUNTS' ||
          r == 'ACCOUNTANT' ||
          r == 'FINANCE' ||
          r == 'BUILDING_MANAGER' ||
          r == 'MANAGER' ||
          r == 'STAFF';
    } else if (m.contains('pos') || m.contains('billing')) {
      if (isInventoryUser || isKitchenUser || isWaiterUser || isCrmUser) return false;
      return r == 'CASHIER' || r == 'POS' || (r == 'MANAGER' && !isInventoryUser && !isCrmUser);
    } else if (m.contains('kitchen') || m.contains('chef') || m.contains('kds')) {
      if (isInventoryUser || isPosUser || isWaiterUser || isCrmUser) return false;
      return r == 'CHEF' || r == 'KITCHEN' || r == 'KDS';
    } else if (m.contains('inventory') || m.contains('stock') || m.contains('purchase') || m.contains('store')) {
      if (isPosUser || isKitchenUser || isWaiterUser || isCrmUser) return false;
      return r == 'INVENTORY' ||
          r == 'STOCK' ||
          r == 'STOREKEEPER' ||
          r == 'BUILDING_MANAGER' ||
          r == 'MANAGER' ||
          r == 'STAFF';
    } else if (m.contains('waiter') || m.contains('captain') || m.contains('server')) {
      if (isInventoryUser || isPosUser || isKitchenUser || isCrmUser) return false;
      return r == 'WAITER' || r == 'CAPTAIN' || r == 'SERVER';
    } else if (m.contains('crm') || m.contains('report')) {
      if (isInventoryUser || isKitchenUser || isWaiterUser || isPosUser) return false;
      return r == 'MANAGER' || r == 'CRM' || isCrmUser;
    } else if (m.contains('admin')) {
      return r == 'ADMIN' || r == 'OWNER' || r == 'SUPER_ADMIN';
    }

    return false;
  }
}
