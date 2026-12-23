import 'package:flutter_test/flutter_test.dart';
import 'package:tapform_widget_components/src/text_field/tapform_input_options.dart';

void main() {
  group('TapformMoney', () {
    test('toDecimalString places the decimal point', () {
      expect(const TapformMoney(123456, decimalDigits: 2).toDecimalString(),
          '1234.56');
      expect(
          const TapformMoney(-5, decimalDigits: 2).toDecimalString(), '-0.05');
      expect(const TapformMoney(0, decimalDigits: 2).toDecimalString(), '0.00');
      expect(
          const TapformMoney(1234, decimalDigits: 0).toDecimalString(), '1234');
    });

    test('is a value type', () {
      const a = TapformMoney(100, decimalDigits: 2, currencyCode: 'USD');
      const b = TapformMoney(100, decimalDigits: 2, currencyCode: 'USD');
      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(a, isNot(const TapformMoney(100, decimalDigits: 0)));
      expect(a.toString(), 'TapformMoney(1.00 USD)');
    });
  });

  group('TapformCurrencyOptions', () {
    test('USD parses and formats', () {
      const usd = TapformCurrencyOptions.usd;
      final money = usd.parse('1,234.56')!;
      expect(money.minorUnits, 123456);
      expect(money.decimalDigits, 2);
      expect(money.currencyCode, 'USD');
      expect(usd.format(money), r'$1,234.56');
      expect(usd.format(money, withSymbol: false), '1,234.56');
      expect(usd.parse(r'$ 1,234.5')!.minorUnits, 123450);
      expect(usd.parse('12')!.minorUnits, 1200);
      expect(usd.parse('USD 7.05')!.minorUnits, 705);
    });

    test('KHR has no minor units', () {
      const khr = TapformCurrencyOptions.khr;
      final money = khr.parse('1,000')!;
      expect(money.minorUnits, 1000);
      expect(money.decimalDigits, 0);
      expect(khr.format(money), '1,000៛');
      expect(khr.parse('1,000៛')!.minorUnits, 1000);
      expect(khr.parse('10.5'), isNull);
    });

    test('EUR uses continental separators', () {
      const eur = TapformCurrencyOptions.eur;
      final money = eur.parse('1.234,56')!;
      expect(money.minorUnits, 123456);
      expect(eur.format(money), '1.234,56 €');
    });

    test('parsing has no floating-point drift', () {
      const usd = TapformCurrencyOptions.usd;
      expect(usd.parse('0.30')!.minorUnits, 30);
      final sum = usd.parse('0.10')!.minorUnits + usd.parse('0.20')!.minorUnits;
      expect(sum, 30);
      expect(usd.parse('19.99')!.minorUnits, 1999);
      expect(usd.parse('1,000,000.01')!.minorUnits, 100000001);
    });

    test('negatives follow allowNegative', () {
      expect(TapformCurrencyOptions.usd.parse('-1.00'), isNull);
      const signed = TapformCurrencyOptions(symbol: r'$', allowNegative: true);
      final money = signed.parse('-1.50')!;
      expect(money.minorUnits, -150);
      expect(signed.format(money), r'-$1.50');
      expect(
          TapformCurrencyOptions.eur.format(
            const TapformMoney(-123456, decimalDigits: 2),
          ),
          '-1.234,56 €');
    });

    test('invalid text is rejected', () {
      const usd = TapformCurrencyOptions.usd;
      expect(usd.parse(''), isNull);
      expect(usd.parse('   '), isNull);
      expect(usd.parse('abc'), isNull);
      expect(usd.parse('1.234'), isNull);
      expect(usd.parse('1.2.3'), isNull);
      expect(usd.parse('99999999999999999999'), isNull);
    });

    test('numberOptions mirror the currency', () {
      final options = TapformCurrencyOptions.eur.numberOptions;
      expect(options.allowDecimal, isTrue);
      expect(options.decimalDigits, 2);
      expect(options.useGrouping, isTrue);
      expect(options.groupSeparator, '.');
      expect(options.decimalSeparator, ',');
      expect(TapformCurrencyOptions.khr.numberOptions.allowDecimal, isFalse);
    });
  });

  group('TapformNumberOptions', () {
    test('parse returns int or double', () {
      const options = TapformNumberOptions(
        allowDecimal: true,
        allowNegative: true,
        useGrouping: true,
      );
      expect(options.parse('1,234'), 1234);
      expect(options.parse('1,234'), isA<int>());
      expect(options.parse('-1,234.5'), -1234.5);
      expect(options.parse('.5'), 0.5);
      expect(options.parse(''), isNull);
      expect(options.parse('1a'), isNull);
      expect(options.parse('-'), isNull);
    });

    test('parse respects sign and decimal settings', () {
      const options = TapformNumberOptions();
      expect(options.parse('12'), 12);
      expect(options.parse('-12'), isNull);
      expect(options.parse('1.5'), isNull);
    });

    test('Khmer digits are understood', () {
      expect(const TapformNumberOptions().parse('១២៣'), 123);
    });

    test('format groups and rounds on decimal digits', () {
      const options = TapformNumberOptions(
        allowDecimal: true,
        decimalDigits: 2,
        useGrouping: true,
      );
      expect(options.format(1234567), '1,234,567');
      expect(options.format(1234.5), '1,234.5');
      expect(options.format(1.005), '1.01');
      expect(options.format(-1.005), '-1.01');
      expect(options.format(9.999), '10');
      expect(options.format(0.001), '0');
      expect(options.format(-0.001), '0');
      expect(options.format(1e21), '1,000,000,000,000,000,000,000');
      expect(const TapformNumberOptions(allowDecimal: true).format(1e-7),
          '0.0000001');
      expect(
        const TapformNumberOptions(
          allowDecimal: true,
          groupSeparator: '.',
          decimalSeparator: ',',
          useGrouping: true,
        ).format(1234.5),
        '1.234,5',
      );
    });

    test('equality', () {
      expect(
        const TapformNumberOptions(allowDecimal: true),
        const TapformNumberOptions(allowDecimal: true),
      );
      expect(
        const TapformNumberOptions(allowDecimal: true),
        isNot(const TapformNumberOptions()),
      );
    });
  });

  group('TapformPercentageOptions', () {
    test('percent scale returns 0–100', () {
      const options = TapformPercentageOptions(decimalDigits: 1);
      expect(options.parse('12.5'), 12.5);
      expect(options.parse('12.5 %'), 12.5);
      expect(options.parse(''), isNull);
      expect(options.parse('x'), isNull);
    });

    test('fraction scale returns 0–1', () {
      const options =
          TapformPercentageOptions(scale: TapformPercentageScale.fraction);
      expect(options.parse('50'), 0.5);
      expect(options.parse('100%'), 1.0);
    });

    test('numberOptions follow digits and min', () {
      expect(
          const TapformPercentageOptions().numberOptions.allowDecimal, isFalse);
      const signed = TapformPercentageOptions(decimalDigits: 2, min: -50);
      expect(signed.numberOptions.allowDecimal, isTrue);
      expect(signed.numberOptions.allowNegative, isTrue);
      expect(signed.numberOptions.decimalDigits, 2);
    });
  });

  group('phone', () {
    test('parse strips formatting and the trunk zero', () {
      const options = TapformPhoneOptions();
      final number = options.parse('012 345 678')!;
      expect(number.country, TapformCountry.cambodia);
      expect(number.nationalNumber, '12345678');
      expect(number.e164, '+85512345678');
      expect(number.hasValidLength, isTrue);
    });

    test('parse drops a repeated dial code', () {
      final number = const TapformPhoneOptions().parse('+855 12 345 678')!;
      expect(number.nationalNumber, '12345678');
      expect(number.e164, '+85512345678');
    });

    test('lengths differ per country', () {
      const options = TapformPhoneOptions();
      final us = options.parse('(201) 555-0123',
          country: TapformCountry.unitedStates)!;
      expect(us.e164, '+12015550123');
      expect(us.hasValidLength, isTrue);
      final short =
          options.parse('201 555', country: TapformCountry.unitedStates)!;
      expect(short.hasValidLength, isFalse);
      final de =
          options.parse('030 1234 5678', country: TapformCountry.germany)!;
      expect(de.nationalNumber, '3012345678');
      expect(de.hasValidLength, isTrue);
    });

    test('without a country the digits are international', () {
      const options = TapformPhoneOptions(countries: []);
      final number = options.parse('+44 20 7946 0958')!;
      expect(number.country, isNull);
      expect(number.e164, '+442079460958');
      expect(number.hasValidLength, isTrue);
      expect(options.parse('---'), isNull);
    });

    test('country equality uses iso and dial codes', () {
      expect(TapformCountry.defaults.first, TapformCountry.cambodia);
      expect(
        const TapformCountry(
            isoCode: 'KH', name: 'Kampuchea', dialCode: '+855'),
        TapformCountry.cambodia,
      );
      expect(TapformCountry.defaults.toSet(), hasLength(12));
    });
  });

  group('TapformCardBrand', () {
    test('detects brands from prefixes', () {
      expect(TapformCardBrand.detect('4242 4242'), TapformCardBrand.visa);
      expect(TapformCardBrand.detect('5555 5555 5555 4444'),
          TapformCardBrand.mastercard);
      expect(TapformCardBrand.detect('2223 0031 2200 3222'),
          TapformCardBrand.mastercard);
      expect(
          TapformCardBrand.detect('3782 822463 10005'), TapformCardBrand.amex);
      expect(TapformCardBrand.detect('6011 1111 1111 1117'),
          TapformCardBrand.discover);
      expect(TapformCardBrand.detect('6500'), TapformCardBrand.discover);
      expect(
          TapformCardBrand.detect('3530 1113 3330 0000'), TapformCardBrand.jcb);
      expect(TapformCardBrand.detect('6200 0000 0000 0005'),
          TapformCardBrand.unionPay);
      expect(TapformCardBrand.detect('3056 9309 0259 04'),
          TapformCardBrand.dinersClub);
      expect(TapformCardBrand.detect('3'), TapformCardBrand.unknown);
      expect(TapformCardBrand.detect(''), TapformCardBrand.unknown);
      expect(TapformCardBrand.detect('9999'), TapformCardBrand.unknown);
    });

    test('Luhn check', () {
      expect(TapformCardBrand.isLuhnValid('4242 4242 4242 4242'), isTrue);
      expect(TapformCardBrand.isLuhnValid('378282246310005'), isTrue);
      expect(TapformCardBrand.isLuhnValid('5555555555554444'), isTrue);
      expect(TapformCardBrand.isLuhnValid('4242424242424241'), isFalse);
      expect(TapformCardBrand.isLuhnValid(''), isFalse);
    });

    test('groups and lengths', () {
      expect(TapformCardBrand.amex.groups, [4, 6, 5]);
      expect(TapformCardBrand.amex.maxLength, 15);
      expect(TapformCardBrand.visa.groups, [4, 4, 4, 4, 3]);
      expect(TapformCardBrand.visa.maxLength, 19);
      expect(TapformCardBrand.amex.displayName, 'American Express');
    });

    test('mask keeps the last digits and brand grouping', () {
      const options = TapformCardOptions();
      expect(options.mask('4242424242424242'), '•••• •••• •••• 4242');
      expect(options.mask('378282246310005'), '•••• •••••• •0005');
      expect(
          const TapformCardOptions(maskCharacter: '*', visibleDigits: 2)
              .mask('4242 4242'),
          '**** **42');
      expect(options.mask(''), '');
    });
  });

  group('TapformPasswordStrength', () {
    test('estimates from length and variety', () {
      expect(
          TapformPasswordStrength.estimate(''), TapformPasswordStrength.weak);
      expect(TapformPasswordStrength.estimate('Ab1!'),
          TapformPasswordStrength.weak);
      expect(TapformPasswordStrength.estimate('password'),
          TapformPasswordStrength.weak);
      expect(TapformPasswordStrength.estimate('Abc12!'),
          TapformPasswordStrength.fair);
      expect(TapformPasswordStrength.estimate('passwordpassword'),
          TapformPasswordStrength.fair);
      expect(TapformPasswordStrength.estimate('Password1'),
          TapformPasswordStrength.good);
      expect(TapformPasswordStrength.estimate('Password1!xyz'),
          TapformPasswordStrength.strong);
    });
  });
}
