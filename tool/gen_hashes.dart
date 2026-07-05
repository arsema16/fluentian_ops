import 'package:bcrypt/bcrypt.dart';

void main() {
  print('Admin:   ' + BCrypt.hashpw('Admin@1234',   BCrypt.gensalt(logRounds: 10)));
  print('Manager: ' + BCrypt.hashpw('Manager@1234', BCrypt.gensalt(logRounds: 10)));
  print('Staff:   ' + BCrypt.hashpw('Staff@1234',   BCrypt.gensalt(logRounds: 10)));
}
