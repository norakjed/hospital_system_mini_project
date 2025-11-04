import 'user.dart';

class Doctor extends User {
  String specialization;

  Doctor(
    String id,
    String username,
    String password,
    String phoneNumber,
    this.specialization,
  ) : super(id, username, password, phoneNumber);
}