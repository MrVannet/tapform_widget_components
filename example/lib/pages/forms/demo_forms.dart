import 'package:flutter/widgets.dart';

import '../form_page.dart';

/// One practical form in the gallery.
@immutable
class DemoForm {
  /// Creates a demo form entry.
  const DemoForm({
    required this.title,
    required this.description,
    required this.builder,
    required this.code,
  });

  /// Name shown on the selector chip.
  final String title;

  /// One-line explanation shown above the form.
  final String description;

  /// Builds the form.
  final WidgetBuilder builder;

  /// A short, copyable code sample of the form's key fields.
  final String code;
}

/// Every form shown on the Form page, in order.
final List<DemoForm> demoForms = [
  DemoForm(
    title: 'Registration',
    description: 'Synchronous rules, a debounced server check for the '
        'username and a password strength meter. Submit waits for every '
        'asynchronous check.',
    builder: (_) => const RegistrationForm(),
    code: r'''
TapformTextField(
  label: 'Username',
  validator: TapformValidators.compose([
    TapformValidators.required('Choose a username'),
    TapformValidators.minLength(3, 'Use at least 3 characters'),
  ]),
  asyncValidator: (value) => api.checkUsername(value),
  validateOnChange: true,
)

// On submit:
if (await TapformTextField.validateForm(formKey)) {
  formKey.currentState!.save();
}''',
  ),
  DemoForm(
    title: 'Login',
    description: 'Filled fields with required markers, autofill hints and '
        'submit on the keyboard action.',
    builder: (_) => const LoginForm(),
    code: r'''
AutofillGroup(
  child: Column(children: [
    TapformTextField.email(
      label: 'Email',
      variant: TapformTextFieldVariant.filled,
      isRequired: true,
      validator: TapformValidators.email('Enter a valid email'),
    ),
    TapformTextField.password(
      label: 'Password',
      variant: TapformTextFieldVariant.filled,
      isRequired: true,
      onSubmitted: (_) => submit(),
    ),
  ]),
)''',
  ),
  DemoForm(
    title: 'OTP',
    description: 'Six cells backed by one text input: typing, paste and SMS '
        'autofill all work, and the code is checked when complete.',
    builder: (_) => const OtpForm(),
    code: r'''
TapformOtpField(
  label: 'Verification code',
  controller: codeController,
  errorText: serverError,
  onCompleted: verify, // called once when the last cell is filled
)''',
  ),
  DemoForm(
    title: 'PIN',
    description: 'Obscured PIN entry with confirmation. Paste is off and '
        'screen readers never hear the digits.',
    builder: (_) => const PinForm(),
    code: r'''
TapformPinField(
  label: 'New PIN',
  isRequired: true,
  validator: TapformValidators.pin(4, 'Enter all 4 digits'),
)''',
  ),
  DemoForm(
    title: 'Search',
    description: 'A pill search field that shows progress while typing and '
        'filters 300 ms after the last keystroke.',
    builder: (_) => const SearchForm(),
    code: r'''
TapformTextField.search(
  variant: TapformTextFieldVariant.pill,
  hintText: 'Search products',
  isLoading: searching,
  onDebouncedChanged: (query) => setState(() => this.query = query),
)''',
  ),
  DemoForm(
    title: 'Profile',
    description: 'Date and time pickers, a dropdown with a disabled option, '
        'asynchronous city suggestions and interest tags.',
    builder: (_) => const ProfileForm(),
    code: r'''
TapformDateField(
  label: 'Date of birth',
  isRequired: true,
  firstDate: DateTime(1900),
  lastDate: DateTime.now(),
),
TapformAutocompleteField<String>(
  label: 'City',
  suggestionsBuilder: api.searchCities, // debounced, stale-safe
),
TapformTagsField<String>(
  label: 'Interests',
  maxTags: 6,
  suggestions: ['Music', 'Travel', 'Cooking'],
)''',
  ),
  DemoForm(
    title: 'Product',
    description: 'Currency and quantity side by side, a searchable '
        'multi-select, keywords and a file field with type, size and count '
        'limits (using a fake picker).',
    builder: (_) => const ProductForm(),
    code: r'''
TapformQuantityField(
  label: 'Stock',
  value: stock,
  max: 999,
  onChanged: (value) => setState(() => stock = value),
),
TapformDropdownField<String>.multiple(
  label: 'Categories',
  searchable: true,
  items: categories,
),
TapformFileField(
  label: 'Images',
  picker: myPicker, // adapt file_picker or any other plugin
  allowMultiple: true,
  allowedExtensions: const ['jpg', 'png', 'pdf'],
  maxFileSize: 5 * 1024 * 1024,
)''',
  ),
  DemoForm(
    title: 'Payment',
    description: 'Currency, card number with brand detection and masking, '
        'expiry and CVC. Fictional values only; nothing is sent.',
    builder: (_) => const PaymentForm(),
    code: r'''
TapformTextField.currency(
  label: 'Amount',
  currencyOptions: TapformCurrencyOptions.usd,
  onAmountChanged: (money) => amount = money, // minor units, no rounding
),
TapformTextField.creditCard(
  label: 'Card number',
  cardOptions: const TapformCardOptions(maskWhenUnfocused: true),
  validator: TapformValidators.creditCard('Check the card number'),
)''',
  ),
  DemoForm(
    title: 'Dynamic validation',
    description: 'The contact field and its rules change with the selected '
        'method; fields validate as you type.',
    builder: (_) => const DynamicValidationForm(),
    code: r'''
if (byEmail)
  TapformTextField.email(
    key: const ValueKey('email'),
    isRequired: true,
    validateOnChange: true,
    validator: TapformValidators.email('Enter a valid email'),
  )
else
  TapformTextField.phone(
    key: const ValueKey('phone'),
    isRequired: true,
    validateOnChange: true,
    validator: TapformValidators.phone('Enter a valid phone number'),
  )''',
  ),
];
