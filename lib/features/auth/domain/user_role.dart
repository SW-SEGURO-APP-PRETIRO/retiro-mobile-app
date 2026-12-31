/// Roles con acceso a la app móvil. `claim` es el valor del JWT.
enum UserRole {
  parent('PADRE'),
  guard('GUARDIA'),
  caregiver('CUIDADOR_FIJO');

  const UserRole(this.claim);

  final String claim;

  static UserRole? fromClaim(String claim) {
    for (final role in values) {
      if (role.claim == claim) return role;
    }
    return null;
  }
}
