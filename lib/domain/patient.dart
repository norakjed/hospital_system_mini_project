import 'user.dart';

class Patient extends User {
  String medicalHistory;

  Patient(
    String id,
    String username,
    String password,
    String phoneNumber,
    this.medicalHistory,
  ) : super(id, username, password, phoneNumber);
}