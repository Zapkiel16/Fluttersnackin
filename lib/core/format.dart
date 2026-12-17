/// 12000 -> "Rp 12.000" (sama dengan number_format() di web).
String rp(int amount) {
  final negatif = amount < 0;
  final digits = amount.abs().toString();
  final b = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    b.write(digits[i]);
    final sisa = digits.length - i - 1;
    if (sisa > 0 && sisa % 3 == 0) b.write('.');
  }
  return '${negatif ? '- ' : ''}Rp $b';
}

/// Nomor HP: hanya angka, diawali 0 (+62 812-3456-7890 -> 081234567890).
String rapikanHp(String hp) {
  final angka = hp.replaceAll(RegExp(r'\D+'), '');
  if (angka.startsWith('62')) return '0${angka.substring(2)}';
  if (angka.startsWith('8')) return '0$angka';
  return angka;
}

final _hpValid = RegExp(r'^08\d{8,12}$');
final _emailValid = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

bool hpValid(String hp) => _hpValid.hasMatch(hp);
bool emailValid(String email) => _emailValid.hasMatch(email);
