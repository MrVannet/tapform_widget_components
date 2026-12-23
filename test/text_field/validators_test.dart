import 'package:flutter_test/flutter_test.dart';
import 'package:tapform_widget_components/src/text_field/tapform_input_options.dart';
import 'package:tapform_widget_components/src/text_field/tapform_validators.dart';

void main() {
  test('required rejects null, empty and whitespace', () {
    final v = TapformValidators.required('req');
    expect(v(null), 'req');
    expect(v(''), 'req');
    expect(v('  '), 'req');
    expect(v('a'), isNull);
  });

  test('email accepts plausible addresses and empty input', () {
    final v = TapformValidators.email('bad');
    expect(v(''), isNull);
    expect(v('a@b.co'), isNull);
    expect(v('a@b'), 'bad');
    expect(v('a b@c.d'), 'bad');
    expect(v('@b.co'), 'bad');
  });

  test('minLength and maxLength count characters', () {
    expect(TapformValidators.minLength(3, 'short')('ab'), 'short');
    expect(TapformValidators.minLength(3, 'short')(''), isNull);
    expect(TapformValidators.minLength(2, 'short')('👍🏽👍🏽'), isNull);
    expect(TapformValidators.maxLength(2, 'long')('abc'), 'long');
    expect(TapformValidators.maxLength(2, 'long')('ab'), isNull);
  });

  test('pattern matches non-empty values', () {
    final v = TapformValidators.pattern(RegExp(r'^\d+$'), 'digits');
    expect(v(''), isNull);
    expect(v('12'), isNull);
    expect(v('1a'), 'digits');
  });

  test('compose returns the first error in order', () {
    final v = TapformValidators.compose([
      TapformValidators.required('req'),
      TapformValidators.minLength(3, 'short'),
    ]);
    expect(v(''), 'req');
    expect(v('ab'), 'short');
    expect(v('abc'), isNull);
  });

  test('length validators count Khmer clusters and emoji once', () {
    // "ការ" has three code points but two user-perceived characters:
    // the vowel sign joins the consonant before it.
    expect('ការ'.length, 3);
    expect(TapformValidators.minLength(2, 'short')('ការ'), isNull);
    expect(TapformValidators.minLength(3, 'short')('ការ'), 'short');
    expect(TapformValidators.maxLength(1, 'long')('👨‍👩‍👧'), isNull);
    expect(TapformValidators.password('weak', minLength: 3)('ការ'), 'weak');
  });

  test('password checks length and character classes', () {
    final v = TapformValidators.password(
      'weak',
      requireUppercase: true,
      requireLowercase: true,
      requireDigit: true,
      requireSymbol: true,
    );
    expect(v(''), isNull);
    expect(v(null), isNull);
    expect(v('Ab1!'), 'weak');
    expect(v('abcdefg1!'), 'weak');
    expect(v('ABCDEFG1!'), 'weak');
    expect(v('Abcdefgh!'), 'weak');
    expect(v('Abcdefgh1'), 'weak');
    expect(v('Abcdefg1!'), isNull);
    expect(TapformValidators.password('short')('abcdefgh'), isNull);
    expect(TapformValidators.password('short')('abcdefg'), 'short');
  });

  test('phone allows formatting and counts digits', () {
    final v = TapformValidators.phone('bad');
    expect(v(''), isNull);
    expect(v('+855 12 345 678'), isNull);
    expect(v('(012) 345-678'), isNull);
    expect(v('012.345.678'), isNull);
    expect(v('12345'), 'bad');
    expect(v('1234567890123456'), 'bad');
    expect(v('12a456789'), 'bad');
    expect(v('855+12345678'), 'bad');
    expect(TapformValidators.phone('bad', minDigits: 3)('123'), isNull);
  });

  test('integer and decimal accept number field text', () {
    final i = TapformValidators.integer('int');
    expect(i(''), isNull);
    expect(i('1,234'), isNull);
    expect(i('-12'), isNull);
    expect(i('1.5'), 'int');
    expect(i('abc'), 'int');
    expect(TapformValidators.integer('int', allowNegative: false)('-1'), 'int');

    final d = TapformValidators.decimal('dec');
    expect(d('1,234.56'), isNull);
    expect(d('-0.5'), isNull);
    expect(d('.5'), isNull);
    expect(d('1.2.3'), 'dec');
    expect(d('-'), 'dec');
    expect(TapformValidators.decimal('dec', allowNegative: false)('-1'), 'dec');
  });

  test('numberRange checks bounds', () {
    final v = TapformValidators.numberRange('range', min: 1, max: 10);
    expect(v(''), isNull);
    expect(v('1'), isNull);
    expect(v('10'), isNull);
    expect(v('0.99'), 'range');
    expect(v('10.01'), 'range');
    expect(v('x'), 'range');
    expect(TapformValidators.numberRange('range', min: 0)('1,000,000'), isNull);
  });

  test('currency parses and compares in minor units', () {
    final v = TapformValidators.currency(
      'money',
      min: const TapformMoney(100, decimalDigits: 2),
      max: const TapformMoney(100000, decimalDigits: 2),
    );
    expect(v(''), isNull);
    expect(v('1.00'), isNull);
    expect(v('1,000.00'), isNull);
    expect(v('0.99'), 'money');
    expect(v('1,000.01'), 'money');
    expect(v('1.234'), 'money');
    expect(v('abc'), 'money');
    final khr = TapformValidators.currency(
      'money',
      options: TapformCurrencyOptions.khr,
      min: const TapformMoney(100, decimalDigits: 0),
    );
    expect(khr('1,000'), isNull);
    expect(khr('99'), 'money');
    expect(khr('1.5'), 'money');
  });

  test('url accepts hosts with or without scheme', () {
    final v = TapformValidators.url('url');
    expect(v(''), isNull);
    expect(v('example.com'), isNull);
    expect(v('https://example.com/path?q=1'), isNull);
    expect(v('http://localhost:8080'), isNull);
    expect(v('localhost:3000'), isNull);
    expect(v('example'), 'url');
    expect(v('ftp://example.com'), 'url');
    expect(v('exa mple.com'), 'url');
    expect(v('https://'), 'url');
    final strict = TapformValidators.url('url', requireScheme: true);
    expect(strict('example.com'), 'url');
    expect(strict('https://example.com'), isNull);
    expect(
      TapformValidators.url('url', schemes: {'ftp'})('ftp://files.example.org'),
      isNull,
    );
  });

  test('percentage accepts a trailing percent sign', () {
    final v = TapformValidators.percentage('pct');
    expect(v(''), isNull);
    expect(v('50'), isNull);
    expect(v('12.5%'), isNull);
    expect(v('100 %'), isNull);
    expect(v('101'), 'pct');
    expect(v('-1'), 'pct');
    expect(v('abc'), 'pct');
    expect(TapformValidators.percentage('pct', min: -10)('-5'), isNull);
  });

  test('otp and pin need exactly the given number of digits', () {
    final otp = TapformValidators.otp(6, 'otp');
    expect(otp(''), isNull);
    expect(otp('123456'), isNull);
    expect(otp('12345'), 'otp');
    expect(otp('1234567'), 'otp');
    expect(otp('12345a'), 'otp');
    expect(otp('១២៣៤៥៦'), 'otp');
    final pin = TapformValidators.pin(4, 'pin');
    expect(pin('1234'), isNull);
    expect(pin('123'), 'pin');
  });

  test('creditCard checks length and Luhn', () {
    final v = TapformValidators.creditCard('card');
    expect(v(''), isNull);
    expect(v('4242 4242 4242 4242'), isNull);
    expect(v('3782-822463-10005'), isNull);
    expect(v('4242 4242 4242 4241'), 'card');
    expect(v('4242'), 'card');
    expect(v('4242 4242 4242 424x'), 'card');
  });

  test('matches compares with the other value at validation time', () {
    var password = 'secret1';
    final v = TapformValidators.matches(() => password, 'mismatch');
    expect(v(''), isNull);
    expect(v('secret1'), isNull);
    expect(v('secret2'), 'mismatch');
    password = 'secret2';
    expect(v('secret2'), isNull);
  });

  test('requiredValue handles nulls, strings and collections', () {
    expect(TapformValidators.requiredValue<DateTime>('req')(null), 'req');
    expect(
      TapformValidators.requiredValue<DateTime>('req')(DateTime(2026)),
      isNull,
    );
    expect(TapformValidators.requiredValue<String>('req')('  '), 'req');
    expect(TapformValidators.requiredValue<List<int>>('req')([]), 'req');
    expect(TapformValidators.requiredValue<List<int>>('req')([1]), isNull);
    expect(TapformValidators.requiredValue<Map<String, int>>('req')({}), 'req');
    expect(TapformValidators.requiredValue<int>('req')(0), isNull);
  });

  test('composeAll works for any type', () {
    final v = TapformValidators.composeAll<int>([
      TapformValidators.requiredValue('req'),
      (value) => value! > 10 ? 'big' : null,
    ]);
    expect(v(null), 'req');
    expect(v(11), 'big');
    expect(v(5), isNull);
  });
}
