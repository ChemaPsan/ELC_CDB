class CdbCurrency {
  final String code;
  final String symbol;
  final String spanishName;
  final String englishName;

  const CdbCurrency({
    required this.code,
    required this.symbol,
    required this.spanishName,
    required this.englishName,
  });

  String label(bool isEnglish) {
    final name = isEnglish ? englishName : spanishName;
    return '$code - $name';
  }
}

class CdbCurrencies {
  CdbCurrencies._();

  static const defaultCode = 'MXN';

  static const supported = [
    CdbCurrency(
      code: 'MXN',
      symbol: r'$',
      spanishName: 'Peso mexicano',
      englishName: 'Mexican peso',
    ),
    CdbCurrency(
      code: 'USD',
      symbol: r'$',
      spanishName: 'Dolar estadounidense',
      englishName: 'US dollar',
    ),
    CdbCurrency(
      code: 'AUD',
      symbol: r'$',
      spanishName: 'Dolar australiano',
      englishName: 'Australian dollar',
    ),
    CdbCurrency(
      code: 'EUR',
      symbol: '€',
      spanishName: 'Euro',
      englishName: 'Euro',
    ),
    CdbCurrency(
      code: 'COP',
      symbol: r'$',
      spanishName: 'Peso colombiano',
      englishName: 'Colombian peso',
    ),
    CdbCurrency(
      code: 'ARS',
      symbol: r'$',
      spanishName: 'Peso argentino',
      englishName: 'Argentine peso',
    ),
    CdbCurrency(
      code: 'CLP',
      symbol: r'$',
      spanishName: 'Peso chileno',
      englishName: 'Chilean peso',
    ),
    CdbCurrency(
      code: 'PEN',
      symbol: 'S/',
      spanishName: 'Sol peruano',
      englishName: 'Peruvian sol',
    ),
    CdbCurrency(
      code: 'BRL',
      symbol: r'R$',
      spanishName: 'Real brasileno',
      englishName: 'Brazilian real',
    ),
    CdbCurrency(
      code: 'CAD',
      symbol: r'$',
      spanishName: 'Dolar canadiense',
      englishName: 'Canadian dollar',
    ),
    CdbCurrency(
      code: 'GBP',
      symbol: '£',
      spanishName: 'Libra esterlina',
      englishName: 'Pound sterling',
    ),
    CdbCurrency(
      code: 'GTQ',
      symbol: 'Q',
      spanishName: 'Quetzal guatemalteco',
      englishName: 'Guatemalan quetzal',
    ),
    CdbCurrency(
      code: 'CRC',
      symbol: '₡',
      spanishName: 'Colon costarricense',
      englishName: 'Costa Rican colon',
    ),
    CdbCurrency(
      code: 'DOP',
      symbol: r'RD$',
      spanishName: 'Peso dominicano',
      englishName: 'Dominican peso',
    ),
  ];

  static String _currentCode = defaultCode;

  static String get currentCode => _currentCode;

  static CdbCurrency get current => byCode(_currentCode);

  static CdbCurrency byCode(String? value) {
    final normalized = normalizeCode(value);
    return supported.firstWhere((currency) => currency.code == normalized);
  }

  static String normalizeCode(String? value) {
    final raw = (value ?? defaultCode).trim().toUpperCase();
    for (final currency in supported) {
      if (currency.code == raw) return currency.code;
    }
    return defaultCode;
  }

  static void setCurrent(String? value) {
    _currentCode = normalizeCode(value);
  }
}

String cdbFormatMoney(double value) {
  final currency = CdbCurrencies.current;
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

  return '$sign${currency.symbol}${out.join()}.$decimals ${currency.code}';
}

String cdbMoneyInput(double value) => value.toStringAsFixed(2);
