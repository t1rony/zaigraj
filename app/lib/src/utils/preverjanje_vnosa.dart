bool isNameValid(String value) {
  final name = value.trim();
  return name.isNotEmpty && name.length <= 50;
}

bool isEmailValid(String email) {
  return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email.trim());
}

bool isPasswordValid(String password) => password.length >= 8;

bool isEmailAndPasswordValid({
  required String email,
  required String password,
}) => isEmailValid(email) && isPasswordValid(password);

bool isNameAndSurnameValid({required String name, required String surname}) =>
    isNameValid(name) && isNameValid(surname);