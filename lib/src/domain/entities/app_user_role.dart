enum AppUserRole { user, partner, admin }

extension AppUserRoleX on AppUserRole {
  String get apiValue {
    switch (this) {
      case AppUserRole.user:
        return 'USER';
      case AppUserRole.partner:
        return 'PARTNER';
      case AppUserRole.admin:
        return 'ADMIN';
    }
  }
}

AppUserRole appUserRoleFromString(String? value) {
  switch ((value ?? '').toUpperCase()) {
    case 'PARTNER':
      return AppUserRole.partner;
    case 'ADMIN':
      return AppUserRole.admin;
    default:
      return AppUserRole.user;
  }
}
