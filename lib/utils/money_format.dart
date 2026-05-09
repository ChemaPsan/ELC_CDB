String cdbFormatMoney(double value) {
  final sign = value < 0 ? '-' : '';
  final fixed = value.abs().toStringAsFixed(2);
  final parts = fixed.split('.');
  final integer = parts.first;
  final decimals = parts.length > 1 ? parts.last : '00';
  final chars = integer.split('');
  final out = <String>[];

  for (var i = 0; i < chars.length; i++) {
    out.add(chars[i]);
    final idxFromEnd = chars.length - 1 - i;
    if (idxFromEnd % 3 == 0 && i != chars.length - 1) {
      out.add(',');
    }
  }

  return '$sign\$${out.join()}.$decimals';
}

String cdbMoneyInput(double value) => value.toStringAsFixed(2);
