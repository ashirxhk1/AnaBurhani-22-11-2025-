import '../models/app_user.dart';

String roleToString(UserRole role) {
  return role.toString().split('.').last;
}

String statusToString(UserStatus status) {
  return status.toString().split('.').last;
}
