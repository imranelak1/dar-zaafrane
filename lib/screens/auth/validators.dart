final _emailRe = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]{2,}$');

String? validateEmail(String? v) {
  final s = v?.trim() ?? '';
  if (s.isEmpty) return 'Saisissez votre adresse e-mail.';
  if (!_emailRe.hasMatch(s)) {
    return 'Adresse e-mail invalide (ex. nom@exemple.fr).';
  }
  return null;
}

String? validateName(String? v) {
  final s = v?.trim() ?? '';
  if (s.isEmpty) return 'Saisissez votre nom.';
  if (s.length < 2) return 'Le nom doit contenir au moins 2 caractères.';
  return null;
}

String? validateNewPassword(String? v) {
  final s = v ?? '';
  if (s.isEmpty) return 'Choisissez un mot de passe.';
  if (s.length < 8) return '8 caractères minimum.';
  return null;
}
