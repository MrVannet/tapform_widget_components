/// Options and value types for the specialised `TapformTextField` input
/// types: numbers, currency, percentages, phone numbers, payment cards and
/// passwords.
///
/// Everything here is plain Dart with no platform or locale dependency.
/// Separators and symbols are configured explicitly; to follow a locale,
/// read its conventions (for example with `package:intl`) and pass them in.
///
/// **Payment cards.** [TapformCardOptions] and [TapformCardBrand] only
/// format, mask and check card numbers on the device. They do not provide
/// payment processing or PCI DSS compliance. Never log or persist card
/// numbers; send them only to a compliant payment provider.
library;

import 'package:flutter/foundation.dart';

/// Where a currency symbol sits relative to the amount.
enum TapformCurrencySymbolPosition {
  /// Before the amount, as in `$1,234.56`.
  prefix,

  /// After the amount, as in `1,000៛`.
  suffix,
}

/// Options for number fields.
///
/// The text in a number field holds an optional leading `-`, the integer
/// digits (grouped with [groupSeparator] when [useGrouping] is on), and,
/// when [allowDecimal] is on, one [decimalSeparator] followed by at most
/// [decimalDigits] fraction digits.
///
/// ```dart
/// const options = TapformNumberOptions(
///   allowDecimal: true,
///   decimalDigits: 2,
///   useGrouping: true,
/// );
/// options.parse('1,234.5'); // 1234.5
/// options.format(1234.5); // '1,234.5'
/// ```
@immutable
class TapformNumberOptions {
  /// Creates number options.
  ///
  /// [decimalDigits] must not be negative. [groupSeparator] and
  /// [decimalSeparator] must be single, different characters.
  const TapformNumberOptions({
    this.allowDecimal = false,
    this.allowNegative = false,
    this.decimalDigits,
    this.useGrouping = false,
    this.groupSeparator = ',',
    this.decimalSeparator = '.',
  })  : assert(
          decimalDigits == null || decimalDigits >= 0,
          'decimalDigits must not be negative',
        ),
        assert(
          groupSeparator.length == 1 && decimalSeparator.length == 1,
          'separators must be single characters',
        ),
        assert(
          groupSeparator != decimalSeparator,
          'groupSeparator and decimalSeparator must differ',
        );

  /// Whether one decimal separator and fraction digits are allowed.
  final bool allowDecimal;

  /// Whether a leading `-` is allowed.
  final bool allowNegative;

  /// The maximum number of fraction digits when [allowDecimal] is on, or
  /// `null` for no limit. `0` behaves like [allowDecimal] off.
  final int? decimalDigits;

  /// Whether the integer part is grouped in threes with [groupSeparator].
  final bool useGrouping;

  /// The character between groups of three integer digits.
  final String groupSeparator;

  /// The character between the integer and fraction digits.
  final String decimalSeparator;

  /// Parses [text] as shown in a number field.
  ///
  /// Group separators and whitespace are ignored. Returns an [int] when
  /// there is no fraction part and a [double] otherwise, or `null` when the
  /// text is empty, malformed, negative while [allowNegative] is off, or
  /// has a fraction while [allowDecimal] is off.
  num? parse(String text) {
    final parts = splitNumber(
      text,
      groupSeparator: groupSeparator,
      decimalSeparator: decimalSeparator,
    );
    if (parts == null) return null;
    if (parts.negative && !allowNegative) return null;
    if (parts.hasSeparator && !allowDecimal) return null;
    final sign = parts.negative ? '-' : '';
    final integer = parts.integer.isEmpty ? '0' : parts.integer;
    if (parts.fraction.isEmpty) {
      return int.tryParse('$sign$integer') ?? double.tryParse('$sign$integer');
    }
    return double.tryParse('$sign$integer.${parts.fraction}');
  }

  /// Formats [value] with these separators.
  ///
  /// Fractions are rounded half away from zero to [decimalDigits] (when
  /// set), working on the decimal digits of [value] rather than on its
  /// binary form, so `1.005` with two digits becomes `1.01`. Trailing
  /// fraction zeros are removed. Non-finite values are returned as
  /// `value.toString()`.
  String format(num value) {
    if (!value.isFinite) return value.toString();
    final decimal = decimalStringOf(value);
    var negative = decimal.startsWith('-');
    final unsigned = negative ? decimal.substring(1) : decimal;
    final dot = unsigned.indexOf('.');
    var integer = dot == -1 ? unsigned : unsigned.substring(0, dot);
    var fraction = dot == -1 ? '' : unsigned.substring(dot + 1);
    final digits = allowDecimal ? decimalDigits : 0;
    if (digits != null && fraction.length > digits) {
      final rounded = roundDecimal(integer, fraction, digits);
      integer = rounded.$1;
      fraction = rounded.$2;
    }
    fraction = fraction.replaceFirst(RegExp(r'0+$'), '');
    if (int.tryParse(integer) == 0 && fraction.isEmpty) negative = false;
    final grouped =
        useGrouping ? groupDigits(integer, groupSeparator) : integer;
    return '${negative ? '-' : ''}$grouped'
        '${fraction.isEmpty ? '' : '$decimalSeparator$fraction'}';
  }

  @override
  bool operator ==(Object other) =>
      other is TapformNumberOptions &&
      other.allowDecimal == allowDecimal &&
      other.allowNegative == allowNegative &&
      other.decimalDigits == decimalDigits &&
      other.useGrouping == useGrouping &&
      other.groupSeparator == groupSeparator &&
      other.decimalSeparator == decimalSeparator;

  @override
  int get hashCode => Object.hash(
        allowDecimal,
        allowNegative,
        decimalDigits,
        useGrouping,
        groupSeparator,
        decimalSeparator,
      );

  @override
  String toString() => 'TapformNumberOptions(allowDecimal: $allowDecimal, '
      'allowNegative: $allowNegative, decimalDigits: $decimalDigits, '
      'useGrouping: $useGrouping, groupSeparator: "$groupSeparator", '
      'decimalSeparator: "$decimalSeparator")';
}

/// A monetary amount stored as an integer number of minor units, such as
/// cents, so that no floating-point rounding can creep in.
///
/// ```dart
/// const price = TapformMoney(123456, decimalDigits: 2, currencyCode: 'USD');
/// price.toDecimalString(); // '1234.56'
/// ```
@immutable
class TapformMoney {
  /// Creates an amount of [minorUnits] with [decimalDigits] fraction digits.
  const TapformMoney(
    this.minorUnits, {
    required this.decimalDigits,
    this.currencyCode,
  }) : assert(decimalDigits >= 0, 'decimalDigits must not be negative');

  /// The amount in minor units: `123456` is `1234.56` with two
  /// [decimalDigits].
  final int minorUnits;

  /// The number of minor-unit digits: 2 for USD, 0 for KHR.
  final int decimalDigits;

  /// An optional ISO 4217 code, such as `USD`.
  final String? currencyCode;

  /// Whether the amount is below zero.
  bool get isNegative => minorUnits < 0;

  /// The amount as a plain decimal string with `.` and no grouping:
  /// `1234.56`, `-0.05`, or `1234` when [decimalDigits] is `0`.
  String toDecimalString() {
    final negative = minorUnits < 0;
    final digits = (negative ? -minorUnits : minorUnits)
        .toString()
        .padLeft(decimalDigits + 1, '0');
    final sign = negative ? '-' : '';
    if (decimalDigits == 0) return '$sign$digits';
    final split = digits.length - decimalDigits;
    return '$sign${digits.substring(0, split)}.${digits.substring(split)}';
  }

  @override
  bool operator ==(Object other) =>
      other is TapformMoney &&
      other.minorUnits == minorUnits &&
      other.decimalDigits == decimalDigits &&
      other.currencyCode == currencyCode;

  @override
  int get hashCode => Object.hash(minorUnits, decimalDigits, currencyCode);

  @override
  String toString() => 'TapformMoney(${toDecimalString()}'
      '${currencyCode == null ? '' : ' $currencyCode'})';
}

/// Options for currency fields.
///
/// The field's text holds the grouped amount without the symbol, for
/// example `1,234.56`; the symbol is shown beside it. [parse] turns that
/// text into a [TapformMoney] using integer arithmetic only.
///
/// ```dart
/// TapformCurrencyOptions.usd.parse('1,234.56'); // 123456 minor units
/// TapformCurrencyOptions.khr.format(
///   const TapformMoney(1000, decimalDigits: 0),
/// ); // '1,000៛'
/// ```
@immutable
class TapformCurrencyOptions {
  /// Creates currency options.
  ///
  /// [decimalDigits] must not be negative. [groupSeparator] and
  /// [decimalSeparator] must be single, different characters.
  const TapformCurrencyOptions({
    required this.symbol,
    this.code,
    this.decimalDigits = 2,
    this.groupSeparator = ',',
    this.decimalSeparator = '.',
    this.symbolPosition = TapformCurrencySymbolPosition.prefix,
    this.symbolSpacing = false,
    this.allowNegative = false,
  })  : assert(decimalDigits >= 0, 'decimalDigits must not be negative'),
        assert(
          groupSeparator.length == 1 && decimalSeparator.length == 1,
          'separators must be single characters',
        ),
        assert(
          groupSeparator != decimalSeparator,
          'groupSeparator and decimalSeparator must differ',
        );

  /// US dollars: `$1,234.56`.
  static const TapformCurrencyOptions usd =
      TapformCurrencyOptions(symbol: r'$', code: 'USD');

  /// Cambodian riel, without minor units: `1,000៛`.
  static const TapformCurrencyOptions khr = TapformCurrencyOptions(
    symbol: '៛',
    code: 'KHR',
    decimalDigits: 0,
    symbolPosition: TapformCurrencySymbolPosition.suffix,
  );

  /// Euros in the common continental style: `1.234,56 €`.
  static const TapformCurrencyOptions eur = TapformCurrencyOptions(
    symbol: '€',
    code: 'EUR',
    groupSeparator: '.',
    decimalSeparator: ',',
    symbolPosition: TapformCurrencySymbolPosition.suffix,
    symbolSpacing: true,
  );

  /// The symbol shown beside the amount, such as `$` or `៛`.
  final String symbol;

  /// An optional ISO 4217 code, such as `USD`, copied into parsed amounts.
  final String? code;

  /// The number of minor-unit digits: 2 for USD, 0 for KHR.
  final int decimalDigits;

  /// The character between groups of three integer digits.
  final String groupSeparator;

  /// The character between the integer and fraction digits.
  final String decimalSeparator;

  /// Where [symbol] sits.
  final TapformCurrencySymbolPosition symbolPosition;

  /// Whether a space separates [symbol] from the amount.
  final bool symbolSpacing;

  /// Whether negative amounts are allowed.
  final bool allowNegative;

  /// Parses [text] as shown in a currency field.
  ///
  /// Group separators, whitespace, [symbol] and [code] are ignored. Returns
  /// `null` when the text is empty or malformed, has more than
  /// [decimalDigits] fraction digits, is negative while [allowNegative] is
  /// off, or does not fit in an [int].
  TapformMoney? parse(String text) {
    var cleaned = text;
    if (symbol.isNotEmpty) cleaned = cleaned.replaceAll(symbol, '');
    final code = this.code;
    if (code != null && code.isNotEmpty) {
      cleaned = cleaned.replaceAll(code, '');
    }
    final parts = splitNumber(
      cleaned,
      groupSeparator: groupSeparator,
      decimalSeparator: decimalSeparator,
    );
    if (parts == null) return null;
    if (parts.negative && !allowNegative) return null;
    if (parts.fraction.length > decimalDigits) return null;
    if (parts.hasSeparator && decimalDigits == 0) return null;
    final digits =
        '${parts.integer}${parts.fraction.padRight(decimalDigits, '0')}';
    final units = int.tryParse(digits.isEmpty ? '0' : digits);
    if (units == null) return null;
    return TapformMoney(
      parts.negative ? -units : units,
      decimalDigits: decimalDigits,
      currencyCode: code,
    );
  }

  /// Formats [money] with these separators, padded to its decimal digits,
  /// with [symbol] placed per [symbolPosition] when [withSymbol] is true.
  ///
  /// A negative sign always comes first: `-$5.00`, `-1.234,56 €`.
  String format(TapformMoney money, {bool withSymbol = true}) {
    final decimal = money.toDecimalString();
    final negative = decimal.startsWith('-');
    final unsigned = negative ? decimal.substring(1) : decimal;
    final dot = unsigned.indexOf('.');
    final integer = dot == -1 ? unsigned : unsigned.substring(0, dot);
    final fraction = dot == -1 ? '' : unsigned.substring(dot + 1);
    final amount = '${groupDigits(integer, groupSeparator)}'
        '${fraction.isEmpty ? '' : '$decimalSeparator$fraction'}';
    final sign = negative ? '-' : '';
    if (!withSymbol || symbol.isEmpty) return '$sign$amount';
    final space = symbolSpacing ? ' ' : '';
    return switch (symbolPosition) {
      TapformCurrencySymbolPosition.prefix => '$sign$symbol$space$amount',
      TapformCurrencySymbolPosition.suffix => '$sign$amount$space$symbol',
    };
  }

  /// The equivalent [TapformNumberOptions], used to filter typing.
  TapformNumberOptions get numberOptions => TapformNumberOptions(
        allowDecimal: decimalDigits > 0,
        allowNegative: allowNegative,
        decimalDigits: decimalDigits,
        useGrouping: true,
        groupSeparator: groupSeparator,
        decimalSeparator: decimalSeparator,
      );

  @override
  bool operator ==(Object other) =>
      other is TapformCurrencyOptions &&
      other.symbol == symbol &&
      other.code == code &&
      other.decimalDigits == decimalDigits &&
      other.groupSeparator == groupSeparator &&
      other.decimalSeparator == decimalSeparator &&
      other.symbolPosition == symbolPosition &&
      other.symbolSpacing == symbolSpacing &&
      other.allowNegative == allowNegative;

  @override
  int get hashCode => Object.hash(
        symbol,
        code,
        decimalDigits,
        groupSeparator,
        decimalSeparator,
        symbolPosition,
        symbolSpacing,
        allowNegative,
      );

  @override
  String toString() => 'TapformCurrencyOptions(symbol: "$symbol", '
      'code: $code, decimalDigits: $decimalDigits)';
}

/// How a percentage field reports its value.
///
/// The field's text always shows percent units (`12.5` means 12.5 %);
/// the scale only changes what [TapformPercentageOptions.parse] returns.
enum TapformPercentageScale {
  /// Values from 0 to 100: `12.5` for 12.5 %.
  percent,

  /// Values from 0 to 1: `0.125` for 12.5 %.
  fraction,
}

/// Options for percentage fields.
///
/// The text always shows percent units, so `50` is fifty percent whatever
/// the [scale]. [min] and [max] are percent units too.
///
/// ```dart
/// const options = TapformPercentageOptions(
///   decimalDigits: 1,
///   scale: TapformPercentageScale.fraction,
/// );
/// options.parse('12.5'); // 0.125
/// ```
@immutable
class TapformPercentageOptions {
  /// Creates percentage options. [min] must not exceed [max].
  const TapformPercentageOptions({
    this.decimalDigits = 0,
    this.min = 0,
    this.max = 100,
    this.scale = TapformPercentageScale.percent,
  })  : assert(decimalDigits >= 0, 'decimalDigits must not be negative'),
        assert(min <= max, 'min must not exceed max');

  /// The maximum number of fraction digits.
  final int decimalDigits;

  /// The smallest value, in percent units.
  final num min;

  /// The largest value, in percent units. Typing past it is refused.
  final num max;

  /// The unit of parsed values.
  final TapformPercentageScale scale;

  /// Parses [text], tolerating a trailing `%` and whitespace.
  ///
  /// Returns percent units or a fraction, depending on [scale], or `null`
  /// when the text is empty or malformed. The range is not checked here;
  /// use `TapformValidators.percentage`.
  double? parse(String text) {
    var cleaned = text.trim();
    if (cleaned.endsWith('%')) {
      cleaned = cleaned.substring(0, cleaned.length - 1);
    }
    final value = const TapformNumberOptions(
      allowDecimal: true,
      allowNegative: true,
    ).parse(cleaned);
    if (value == null) return null;
    return switch (scale) {
      TapformPercentageScale.percent => value.toDouble(),
      TapformPercentageScale.fraction => value / 100,
    };
  }

  /// The equivalent [TapformNumberOptions], used to filter typing.
  TapformNumberOptions get numberOptions => TapformNumberOptions(
        allowDecimal: decimalDigits > 0,
        allowNegative: min < 0,
        decimalDigits: decimalDigits,
      );

  @override
  bool operator ==(Object other) =>
      other is TapformPercentageOptions &&
      other.decimalDigits == decimalDigits &&
      other.min == min &&
      other.max == max &&
      other.scale == scale;

  @override
  int get hashCode => Object.hash(decimalDigits, min, max, scale);

  @override
  String toString() => 'TapformPercentageOptions(decimalDigits: '
      '$decimalDigits, min: $min, max: $max, scale: ${scale.name})';
}

/// A country for phone number entry.
///
/// Countries differ in how many digits a national number has, so each one
/// declares [minDigits] and [maxDigits]. The presets cover common cases
/// only; add your own countries for full coverage.
///
/// ```dart
/// const laos = TapformCountry(
///   isoCode: 'LA',
///   name: 'Laos',
///   dialCode: '+856',
///   pattern: '## ## ### ###',
///   minDigits: 8,
///   maxDigits: 10,
///   flag: '🇱🇦',
/// );
/// ```
@immutable
class TapformCountry {
  /// Creates a country. [minDigits] must not exceed [maxDigits].
  const TapformCountry({
    required this.isoCode,
    required this.name,
    required this.dialCode,
    this.pattern,
    this.minDigits = 4,
    this.maxDigits = 15,
    this.flag,
  }) : assert(minDigits <= maxDigits, 'minDigits must not exceed maxDigits');

  /// Cambodia (+855).
  static const TapformCountry cambodia = TapformCountry(
    isoCode: 'KH',
    name: 'Cambodia',
    dialCode: '+855',
    pattern: '## ### ####',
    minDigits: 8,
    maxDigits: 9,
    flag: '🇰🇭',
  );

  /// United States (+1).
  static const TapformCountry unitedStates = TapformCountry(
    isoCode: 'US',
    name: 'United States',
    dialCode: '+1',
    pattern: '(###) ###-####',
    minDigits: 10,
    maxDigits: 10,
    flag: '🇺🇸',
  );

  /// United Kingdom (+44).
  static const TapformCountry unitedKingdom = TapformCountry(
    isoCode: 'GB',
    name: 'United Kingdom',
    dialCode: '+44',
    pattern: '#### ######',
    minDigits: 10,
    maxDigits: 10,
    flag: '🇬🇧',
  );

  /// Thailand (+66).
  static const TapformCountry thailand = TapformCountry(
    isoCode: 'TH',
    name: 'Thailand',
    dialCode: '+66',
    pattern: '## ### ####',
    minDigits: 9,
    maxDigits: 9,
    flag: '🇹🇭',
  );

  /// Vietnam (+84).
  static const TapformCountry vietnam = TapformCountry(
    isoCode: 'VN',
    name: 'Vietnam',
    dialCode: '+84',
    pattern: '### ### ####',
    minDigits: 9,
    maxDigits: 10,
    flag: '🇻🇳',
  );

  /// Singapore (+65).
  static const TapformCountry singapore = TapformCountry(
    isoCode: 'SG',
    name: 'Singapore',
    dialCode: '+65',
    pattern: '#### ####',
    minDigits: 8,
    maxDigits: 8,
    flag: '🇸🇬',
  );

  /// Japan (+81).
  static const TapformCountry japan = TapformCountry(
    isoCode: 'JP',
    name: 'Japan',
    dialCode: '+81',
    pattern: '##-####-####',
    minDigits: 10,
    maxDigits: 10,
    flag: '🇯🇵',
  );

  /// Australia (+61).
  static const TapformCountry australia = TapformCountry(
    isoCode: 'AU',
    name: 'Australia',
    dialCode: '+61',
    pattern: '### ### ###',
    minDigits: 9,
    maxDigits: 9,
    flag: '🇦🇺',
  );

  /// France (+33).
  static const TapformCountry france = TapformCountry(
    isoCode: 'FR',
    name: 'France',
    dialCode: '+33',
    pattern: '# ## ## ## ##',
    minDigits: 9,
    maxDigits: 9,
    flag: '🇫🇷',
  );

  /// Germany (+49). National numbers vary in length, so no pattern.
  static const TapformCountry germany = TapformCountry(
    isoCode: 'DE',
    name: 'Germany',
    dialCode: '+49',
    minDigits: 10,
    maxDigits: 11,
    flag: '🇩🇪',
  );

  /// India (+91).
  static const TapformCountry india = TapformCountry(
    isoCode: 'IN',
    name: 'India',
    dialCode: '+91',
    pattern: '##### #####',
    minDigits: 10,
    maxDigits: 10,
    flag: '🇮🇳',
  );

  /// China (+86).
  static const TapformCountry china = TapformCountry(
    isoCode: 'CN',
    name: 'China',
    dialCode: '+86',
    pattern: '### #### ####',
    minDigits: 11,
    maxDigits: 11,
    flag: '🇨🇳',
  );

  /// Every preset country, Cambodia first.
  static const List<TapformCountry> defaults = [
    cambodia,
    unitedStates,
    unitedKingdom,
    thailand,
    vietnam,
    singapore,
    japan,
    australia,
    france,
    germany,
    india,
    china,
  ];

  /// The ISO 3166-1 alpha-2 code, such as `KH`.
  final String isoCode;

  /// The display name, such as `Cambodia`. Not localised.
  final String name;

  /// The international dialling code with `+`, such as `+855`.
  final String dialCode;

  /// The layout of a national number, with `#` for each digit, such as
  /// `## ### ####`. When `null`, digits are not grouped.
  final String? pattern;

  /// The fewest digits in a national number, without the trunk `0`.
  final int minDigits;

  /// The most digits in a national number, without the trunk `0`.
  final int maxDigits;

  /// An optional flag emoji.
  final String? flag;

  @override
  bool operator ==(Object other) =>
      other is TapformCountry &&
      other.isoCode == isoCode &&
      other.dialCode == dialCode;

  @override
  int get hashCode => Object.hash(isoCode, dialCode);

  @override
  String toString() => 'TapformCountry($isoCode, $dialCode)';
}

/// A phone number split into its country and national digits.
@immutable
class TapformPhoneNumber {
  /// Creates a phone number.
  const TapformPhoneNumber({
    required this.country,
    required this.nationalNumber,
  });

  /// The selected country, or `null` when the number was entered in full
  /// international form.
  final TapformCountry? country;

  /// The national digits only, without formatting and without the trunk
  /// `0`. Without a [country], all digits including the country code.
  final String nationalNumber;

  String get _significantDigits =>
      country != null && nationalNumber.startsWith('0')
          ? nationalNumber.substring(1)
          : nationalNumber;

  /// The number in E.164 form, such as `+85512345678`.
  ///
  /// With a [country], its dial code is followed by the national digits,
  /// dropping one leading trunk `0`. (Countries that keep the leading zero
  /// internationally, such as Italy, are not covered.) Without a country,
  /// the digits are assumed to start with the country code.
  String get e164 {
    final country = this.country;
    if (country == null) return '+$nationalNumber';
    return '${country.dialCode}$_significantDigits';
  }

  /// Whether the number of national digits is within the country's
  /// [TapformCountry.minDigits] and [TapformCountry.maxDigits], or within
  /// 4 to 15 digits without a country.
  bool get hasValidLength {
    final length = _significantDigits.length;
    final country = this.country;
    if (country == null) return length >= 4 && length <= 15;
    return length >= country.minDigits && length <= country.maxDigits;
  }

  @override
  bool operator ==(Object other) =>
      other is TapformPhoneNumber &&
      other.country == country &&
      other.nationalNumber == nationalNumber;

  @override
  int get hashCode => Object.hash(country, nationalNumber);

  /// Returns [e164]. Phone numbers are personal data; avoid logging them.
  @override
  String toString() => e164;
}

/// Options for phone number fields.
@immutable
class TapformPhoneOptions {
  /// Creates phone options.
  const TapformPhoneOptions({
    this.countries = TapformCountry.defaults,
    this.initialCountry,
    this.showCountrySelector = true,
    this.formatAsYouType = true,
  });

  /// The countries offered by the country selector. Must not be empty.
  final List<TapformCountry> countries;

  /// The country selected at first. When `null`, the first of [countries].
  final TapformCountry? initialCountry;

  /// Whether a country selector is shown before the number.
  final bool showCountrySelector;

  /// Whether digits are laid out with the country's
  /// [TapformCountry.pattern] while typing.
  final bool formatAsYouType;

  /// The country used when none has been chosen.
  TapformCountry? get defaultCountry =>
      initialCountry ?? (countries.isEmpty ? null : countries.first);

  /// Parses [text] for [country] (default: [defaultCountry]).
  ///
  /// Formatting characters are ignored and one leading trunk `0` is
  /// dropped. When the text starts with `+` followed by the country's dial
  /// code, the code is dropped too. Returns `null` when there are no
  /// digits.
  TapformPhoneNumber? parse(String text, {TapformCountry? country}) {
    final selected = country ?? defaultCountry;
    final trimmed = text.trimLeft();
    var digits = digitsOf(trimmed);
    if (digits.isEmpty) return null;
    if (selected == null) {
      return TapformPhoneNumber(country: null, nationalNumber: digits);
    }
    final dial = digitsOf(selected.dialCode);
    if (trimmed.startsWith('+') && digits.startsWith(dial)) {
      digits = digits.substring(dial.length);
    }
    if (digits.startsWith('0')) digits = digits.substring(1);
    if (digits.isEmpty) return null;
    return TapformPhoneNumber(country: selected, nationalNumber: digits);
  }

  @override
  bool operator ==(Object other) =>
      other is TapformPhoneOptions &&
      listEquals(other.countries, countries) &&
      other.initialCountry == initialCountry &&
      other.showCountrySelector == showCountrySelector &&
      other.formatAsYouType == formatAsYouType;

  @override
  int get hashCode => Object.hash(
        Object.hashAll(countries),
        initialCountry,
        showCountrySelector,
        formatAsYouType,
      );
}

/// A payment card network, detected from the leading digits of a card
/// number.
///
/// Detection, grouping and the Luhn check are conveniences for entry only.
/// They do not provide payment processing or PCI compliance.
enum TapformCardBrand {
  /// Visa: starts with 4.
  visa,

  /// Mastercard: 51–55 or 2221–2720.
  mastercard,

  /// American Express: 34 or 37.
  amex,

  /// Discover: 6011, 644–649 or 65.
  discover,

  /// JCB: 3528–3589.
  jcb,

  /// UnionPay: 62.
  unionPay,

  /// Diners Club: 300–305, 36, 38 or 39.
  dinersClub,

  /// Not (yet) recognised.
  unknown;

  /// Detects the brand from the leading digits of [digits]. Non-digits are
  /// ignored. Returns [unknown] until enough digits are known.
  static TapformCardBrand detect(String digits) {
    final d = digitsOf(digits);
    int? prefix(int length) =>
        d.length >= length ? int.parse(d.substring(0, length)) : null;
    bool inRange(int length, int from, int to) {
      final p = prefix(length);
      return p != null && p >= from && p <= to;
    }

    if (d.isEmpty) return unknown;
    if (d.startsWith('4')) return visa;
    if (inRange(2, 34, 34) || inRange(2, 37, 37)) return amex;
    if (inRange(2, 51, 55) || inRange(4, 2221, 2720)) return mastercard;
    if (inRange(4, 6011, 6011) || inRange(3, 644, 649) || inRange(2, 65, 65)) {
      return discover;
    }
    if (inRange(2, 62, 62)) return unionPay;
    if (inRange(4, 3528, 3589)) return jcb;
    if (inRange(3, 300, 305) || inRange(2, 36, 36) || inRange(2, 38, 39)) {
      return dinersClub;
    }
    return unknown;
  }

  /// Whether [digits] passes the Luhn checksum. Non-digits are ignored;
  /// an input without digits fails.
  static bool isLuhnValid(String digits) {
    final d = digitsOf(digits);
    if (d.isEmpty) return false;
    var sum = 0;
    var doubleIt = false;
    for (var i = d.length - 1; i >= 0; i--) {
      var n = d.codeUnitAt(i) - 0x30;
      if (doubleIt) {
        n *= 2;
        if (n > 9) n -= 9;
      }
      sum += n;
      doubleIt = !doubleIt;
    }
    return sum % 10 == 0;
  }

  /// The sizes of the digit groups shown for this brand.
  List<int> get groups => switch (this) {
        amex => const [4, 6, 5],
        dinersClub => const [4, 6, 4],
        _ => const [4, 4, 4, 4, 3],
      };

  /// The longest card number of this brand.
  int get maxLength => switch (this) {
        amex => 15,
        dinersClub => 14,
        _ => 19,
      };

  /// A display name, such as `American Express`. Not localised.
  String get displayName => switch (this) {
        visa => 'Visa',
        mastercard => 'Mastercard',
        amex => 'American Express',
        discover => 'Discover',
        jcb => 'JCB',
        unionPay => 'UnionPay',
        dinersClub => 'Diners Club',
        unknown => 'Card',
      };
}

/// Options for card number fields.
///
/// These options do not provide payment processing or PCI compliance.
/// Never log or persist card numbers.
@immutable
class TapformCardOptions {
  /// Creates card options. [visibleDigits] must not be negative.
  const TapformCardOptions({
    this.detectBrand = true,
    this.maskWhenUnfocused = false,
    this.maskCharacter = '•',
    this.visibleDigits = 4,
    this.showBrandIcon = true,
  }) : assert(visibleDigits >= 0, 'visibleDigits must not be negative');

  /// Whether the brand is detected while typing, to choose its grouping.
  final bool detectBrand;

  /// Whether all but the last [visibleDigits] digits are hidden while the
  /// field is not focused.
  final bool maskWhenUnfocused;

  /// The character drawn for each hidden digit.
  final String maskCharacter;

  /// How many trailing digits stay visible when masked.
  final int visibleDigits;

  /// Whether an icon for the detected brand is shown.
  final bool showBrandIcon;

  /// Masks [digits], keeping the last [visibleDigits], grouped by brand:
  /// `•••• •••• •••• 4242`. Non-digits are ignored.
  String mask(String digits) {
    final d = digitsOf(digits);
    final visibleFrom = d.length - visibleDigits;
    final groups = (detectBrand ? TapformCardBrand.detect(d) : null)?.groups ??
        TapformCardBrand.unknown.groups;
    final buffer = StringBuffer();
    var index = 0;
    for (final group in groups) {
      if (index >= d.length) break;
      if (buffer.isNotEmpty) buffer.write(' ');
      for (var i = 0; i < group && index < d.length; i++, index++) {
        buffer.write(index < visibleFrom ? maskCharacter : d[index]);
      }
    }
    while (index < d.length) {
      buffer.write(index < visibleFrom ? maskCharacter : d[index]);
      index++;
    }
    return buffer.toString();
  }

  @override
  bool operator ==(Object other) =>
      other is TapformCardOptions &&
      other.detectBrand == detectBrand &&
      other.maskWhenUnfocused == maskWhenUnfocused &&
      other.maskCharacter == maskCharacter &&
      other.visibleDigits == visibleDigits &&
      other.showBrandIcon == showBrandIcon;

  @override
  int get hashCode => Object.hash(
        detectBrand,
        maskWhenUnfocused,
        maskCharacter,
        visibleDigits,
        showBrandIcon,
      );
}

/// A rough password strength rating.
enum TapformPasswordStrength {
  /// Short or a single kind of character.
  weak,

  /// Some length or variety.
  fair,

  /// Reasonable length and variety.
  good,

  /// Long and varied.
  strong;

  /// Estimates the strength of [password] from its length (8 and 12
  /// characters) and the kinds of characters it uses (lower case, upper
  /// case, digits, others).
  ///
  /// This is a simple heuristic for user feedback, not a security check.
  /// The password is not stored or logged.
  static TapformPasswordStrength estimate(String password) {
    final length = password.runes.length;
    if (length < 6) return weak;
    var classes = 0;
    if (RegExp(r'\p{Ll}', unicode: true).hasMatch(password)) classes++;
    if (RegExp(r'\p{Lu}', unicode: true).hasMatch(password)) classes++;
    if (RegExp(r'\p{Nd}', unicode: true).hasMatch(password)) classes++;
    if (RegExp(r'[^\p{Ll}\p{Lu}\p{Nd}\s]', unicode: true).hasMatch(password)) {
      classes++;
    }
    var score = (length >= 8 ? 1 : 0) + (length >= 12 ? 1 : 0);
    if (classes > 1) score += classes - 1;
    if (length < 8 && score > 2) score = 2;
    return switch (score) {
      <= 1 => weak,
      2 => fair,
      3 => good,
      _ => strong,
    };
  }
}

/// Rates a password; see [TapformPasswordStrength.estimate].
typedef TapformPasswordStrengthEstimator = TapformPasswordStrength Function(
  String password,
);

// ---------------------------------------------------------------------------
// Internal helpers shared with the validators and formatters.

/// The ASCII digit for [codeUnit], also mapping Khmer (០–៩), Arabic-Indic,
/// Extended Arabic-Indic and full-width digits; `null` for anything else.
/// Internal.
String? asciiDigitOf(int codeUnit) {
  const zeros = [0x30, 0x17E0, 0x0660, 0x06F0, 0xFF10];
  for (final zero in zeros) {
    if (codeUnit >= zero && codeUnit <= zero + 9) {
      return String.fromCharCode(0x30 + codeUnit - zero);
    }
  }
  return null;
}

/// The ASCII digits in [text], in order. Internal.
String digitsOf(String text) {
  final buffer = StringBuffer();
  for (final unit in text.codeUnits) {
    final digit = asciiDigitOf(unit);
    if (digit != null) buffer.write(digit);
  }
  return buffer.toString();
}

/// Groups [digits] in threes from the right with [separator]. Internal.
String groupDigits(String digits, String separator) {
  if (digits.length <= 3) return digits;
  final buffer = StringBuffer();
  final first = digits.length % 3;
  if (first > 0) buffer.write(digits.substring(0, first));
  for (var i = first; i < digits.length; i += 3) {
    if (buffer.isNotEmpty) buffer.write(separator);
    buffer.write(digits.substring(i, i + 3));
  }
  return buffer.toString();
}

/// The parts of a parsed number. Internal.
typedef NumberParts = ({
  bool negative,
  String integer,
  bool hasSeparator,
  String fraction,
});

/// Splits [text] into sign, integer and fraction digits, ignoring
/// whitespace and [groupSeparator]. Returns `null` when the text has no
/// digits or any other character. Internal.
NumberParts? splitNumber(
  String text, {
  required String groupSeparator,
  required String decimalSeparator,
}) {
  var negative = false;
  var hasSeparator = false;
  final integer = StringBuffer();
  final fraction = StringBuffer();
  var seenContent = false;
  for (final char in text.split('')) {
    final unit = char.codeUnitAt(0);
    final digit = asciiDigitOf(unit);
    if (digit != null) {
      (hasSeparator ? fraction : integer).write(digit);
      seenContent = true;
    } else if (_isSpace(unit) || char == groupSeparator) {
      if (char == groupSeparator && hasSeparator) return null;
      continue;
    } else if (char == '-' && !seenContent && !negative) {
      negative = true;
    } else if (char == decimalSeparator && !hasSeparator) {
      hasSeparator = true;
      seenContent = true;
    } else {
      return null;
    }
  }
  if (integer.isEmpty && fraction.isEmpty) return null;
  return (
    negative: negative,
    integer: integer.toString(),
    hasSeparator: hasSeparator,
    fraction: fraction.toString(),
  );
}

bool _isSpace(int unit) =>
    unit == 0x20 ||
    unit == 0x09 ||
    unit == 0xA0 ||
    unit == 0x202F ||
    unit == 0x2009;

/// The plain decimal (non-exponential) string of a finite [value]. Internal.
String decimalStringOf(num value) {
  if (value is int) return value.toString();
  final text = value.toString();
  if (!text.contains('e') && !text.contains('E')) {
    return text.endsWith('.0') ? text.substring(0, text.length - 2) : text;
  }
  // Exponential form: very large or very small values.
  return value.abs() >= 1 ? BigInt.from(value).toString() : _smallFixed(value);
}

String _smallFixed(num value) {
  final fixed = value.toStringAsFixed(20);
  return fixed.replaceFirst(RegExp(r'\.?0+$'), '');
}

/// Rounds `integer.fraction` to [digits] fraction digits, half away from
/// zero, on the decimal strings. Internal.
(String, String) roundDecimal(String integer, String fraction, int digits) {
  final keep = fraction.substring(0, digits);
  final roundUp = fraction.codeUnitAt(digits) >= 0x35;
  if (!roundUp) return (integer, keep);
  // Add one unit in the last kept place.
  final all = '$integer$keep'.split('').map(int.parse).toList();
  var i = all.length - 1;
  while (i >= 0) {
    if (all[i] == 9) {
      all[i] = 0;
      i--;
    } else {
      all[i]++;
      break;
    }
  }
  var joined = all.join();
  if (i < 0) joined = '1$joined';
  final split = joined.length - digits;
  return (joined.substring(0, split), joined.substring(split));
}
