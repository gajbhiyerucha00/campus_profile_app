class Validators {

  static bool validName(String name) {
    RegExp regex = RegExp(r'^[A-Za-z]+$');
    return regex.hasMatch(name);
  }

  static bool validPRN(String prn) {
    RegExp regex = RegExp(r'^\d{8}$');
    return regex.hasMatch(prn);
  }

  static bool validMobile(String mobile) {
    RegExp regex = RegExp(r'^\d{10}$');
    return regex.hasMatch(mobile);
  }

  static bool validEmail(String email) {
    RegExp regex =
        RegExp(r'^[a-z0-9]+@[a-z0-9]+\.[a-z]+$');
    return regex.hasMatch(email);
  }
}