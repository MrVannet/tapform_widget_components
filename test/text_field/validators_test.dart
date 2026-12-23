import 'package:flutter_test/flutter_test.dart';
import 'package:tapform_widget_components/tapform_widget_components.dart';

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
}
