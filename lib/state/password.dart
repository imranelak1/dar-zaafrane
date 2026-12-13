import 'dart:convert';

import 'package:crypto/crypto.dart';

/// Hachage SHA-256 avec sel fixe. Suffisant pour une démo locale ;
/// un vrai backend utiliserait bcrypt/argon2 côté serveur.
String hashPassword(String password) =>
    sha256.convert(utf8.encode('dar-zaafrane::$password')).toString();
