class User {
  final String _id;
  final String _username;
  final String _password;
  final String _phoneNumber;

  User(this._id, this._username, this._password, this._phoneNumber);

  String get id => _id;
  String get username => _username;
  String get password => _password;
  String get phoneNumber => _phoneNumber;

}
