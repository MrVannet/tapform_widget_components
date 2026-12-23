import 'package:flutter/material.dart';
import 'package:tapform_widget_components/tapform_widget_components.dart';

import 'code_block.dart';
import 'forms/demo_forms.dart';
import 'forms/fake_file_picker.dart';

/// Practical forms built from the package's fields.
class FormPage extends StatefulWidget {
  /// Creates the form page.
  const FormPage({super.key});

  @override
  State<FormPage> createState() => _FormPageState();
}

class _FormPageState extends State<FormPage> {
  DemoForm _form = demoForms.first;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final form in demoForms)
                  ChoiceChip(
                    label: Text(form.title),
                    selected: form == _form,
                    onSelected: (_) => setState(() => _form = form),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              _form.description,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: KeyedSubtree(
                  key: ValueKey(_form.title),
                  child: _form.builder(context),
                ),
              ),
            ),
            const SizedBox(height: 24),
            CodeBlock(_form.code),
          ],
        );
      },
    );
  }
}

/// Shows a snack bar confirming a demo submission.
void showSubmitted(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

/// A registration form with synchronous and asynchronous validation.
class RegistrationForm extends StatefulWidget {
  /// Creates the registration form.
  const RegistrationForm({super.key});

  @override
  State<RegistrationForm> createState() => _RegistrationFormState();
}

class _RegistrationFormState extends State<RegistrationForm> {
  final _formKey = GlobalKey<FormState>();
  final _password = TextEditingController();
  bool _submitting = false;
  String? _serverError;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  /// A fake server check: some usernames are taken.
  static Future<String?> _checkUsername(String value) async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    const taken = {'admin', 'ada', 'root'};
    return taken.contains(value.toLowerCase())
        ? 'This username is already taken'
        : null;
  }

  Future<void> _submit() async {
    setState(() => _submitting = true);
    final valid = await TapformTextField.validateForm(_formKey);
    if (!mounted) return;
    if (!valid) {
      setState(() => _submitting = false);
      return;
    }
    _formKey.currentState!.save();
    await Future<void>.delayed(const Duration(seconds: 1));
    if (!mounted) return;
    setState(() => _submitting = false);
    showSubmitted(context, 'Account created');
  }

  @override
  Widget build(BuildContext context) {
    const gap = SizedBox(height: 16);
    return Form(
      key: _formKey,
      child: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TapformTextField(
              label: 'Full name',
              autofillHints: const [AutofillHints.name],
              textCapitalization: TextCapitalization.words,
              validator: TapformValidators.required('Enter your name'),
            ),
            gap,
            TapformTextField(
              label: 'Username',
              helperText: 'Try "ada" to see the server check',
              autofillHints: const [AutofillHints.newUsername],
              validator: TapformValidators.compose([
                TapformValidators.required('Choose a username'),
                TapformValidators.minLength(3, 'Use at least 3 characters'),
              ]),
              asyncValidator: _checkUsername,
              validateOnChange: true,
            ),
            gap,
            TapformTextField.email(
              label: 'Email',
              errorText: _serverError,
              onChanged: (_) {
                if (_serverError != null) setState(() => _serverError = null);
              },
              validator: TapformValidators.compose([
                TapformValidators.required('Enter your email'),
                TapformValidators.email('Enter a valid email address'),
              ]),
            ),
            gap,
            TapformTextField.password(
              label: 'Password',
              controller: _password,
              showStrengthIndicator: true,
              autofillHints: const [AutofillHints.newPassword],
              validator: TapformValidators.compose([
                TapformValidators.required('Enter a password'),
                TapformValidators.minLength(8, 'Use at least 8 characters'),
              ]),
            ),
            gap,
            TapformTextField.password(
              label: 'Confirm password',
              autofillHints: const [AutofillHints.newPassword],
              validator: (value) =>
                  value == _password.text ? null : 'Passwords do not match',
            ),
            gap,
            const TapformTextField.number(
              label: 'Age (optional)',
              maxLength: 3,
            ),
            gap,
            TapformButton(
              label: 'Create account',
              isFullWidth: true,
              isLoading: _submitting,
              onPressed: _submit,
            ),
            const SizedBox(height: 8),
            TapformButton(
              label: 'Reset',
              variant: TapformButtonVariant.text,
              isFullWidth: true,
              onPressed: () {
                _formKey.currentState!.reset();
                setState(() => _serverError = null);
              },
            ),
            TapformButton(
              label: 'Simulate "email taken" from server',
              variant: TapformButtonVariant.text,
              isFullWidth: true,
              onPressed: () => setState(
                () => _serverError = 'This email is already registered',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A sign-in form.
class LoginForm extends StatefulWidget {
  /// Creates the login form.
  const LoginForm({super.key});

  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  final _formKey = GlobalKey<FormState>();
  bool _busy = false;

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _busy = true);
    await Future<void>.delayed(const Duration(seconds: 1));
    if (!mounted) return;
    setState(() => _busy = false);
    showSubmitted(context, 'Signed in');
  }

  @override
  Widget build(BuildContext context) {
    const gap = SizedBox(height: 16);
    return Form(
      key: _formKey,
      child: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TapformTextField.email(
              label: 'Email',
              variant: TapformTextFieldVariant.filled,
              isRequired: true,
              prefixIcon: const Icon(Icons.mail_outline),
              validator: TapformValidators.email('Enter a valid email'),
            ),
            gap,
            TapformTextField.password(
              label: 'Password',
              variant: TapformTextFieldVariant.filled,
              isRequired: true,
              prefixIcon: const Icon(Icons.lock_outline),
              onSubmitted: (_) => _submit(),
            ),
            gap,
            TapformButton(
              label: 'Sign in',
              isFullWidth: true,
              isLoading: _busy,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}

/// A search box with debounced results.
class SearchForm extends StatefulWidget {
  /// Creates the search demo.
  const SearchForm({super.key});

  @override
  State<SearchForm> createState() => _SearchFormState();
}

class _SearchFormState extends State<SearchForm> {
  static const _products = [
    'Aurora desk lamp',
    'Basalt water bottle',
    'Cedar notebook',
    'Drift wireless mouse',
    'Ember coffee mug',
    'Fjord backpack',
    'Glacier phone stand',
    'Harbor tote bag',
  ];

  String _query = '';
  bool _searching = false;

  @override
  Widget build(BuildContext context) {
    final results = _products
        .where((p) => p.toLowerCase().contains(_query.toLowerCase()))
        .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TapformTextField.search(
          variant: TapformTextFieldVariant.pill,
          hintText: 'Search products',
          isLoading: _searching,
          onChanged: (_) => setState(() => _searching = true),
          onDebouncedChanged: (value) => setState(() {
            _query = value;
            _searching = false;
          }),
        ),
        const SizedBox(height: 12),
        if (results.isEmpty)
          const ListTile(title: Text('No products found'))
        else
          for (final product in results)
            ListTile(
              leading: const Icon(Icons.inventory_2_outlined),
              title: Text(product),
            ),
      ],
    );
  }
}

/// A payment form with fictional card details.
class PaymentForm extends StatefulWidget {
  /// Creates the payment form.
  const PaymentForm({super.key});

  @override
  State<PaymentForm> createState() => _PaymentFormState();
}

class _PaymentFormState extends State<PaymentForm> {
  static String _brandName(TapformCardBrand brand) => switch (brand) {
        TapformCardBrand.visa => 'Visa',
        TapformCardBrand.mastercard => 'Mastercard',
        TapformCardBrand.amex => 'American Express',
        _ => brand.name,
      };

  final _formKey = GlobalKey<FormState>();
  TapformCardBrand _brand = TapformCardBrand.unknown;
  TapformMoney? _amount;

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final amount = _amount;
    showSubmitted(
      context,
      amount == null
          ? 'Payment details are valid (demo only)'
          : 'Would pay ${amount.minorUnits / 100} USD (demo only)',
    );
  }

  @override
  Widget build(BuildContext context) {
    const gap = SizedBox(height: 16);
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Card.filled(
            child: ListTile(
              leading: Icon(Icons.info_outline),
              title: Text('Demo only'),
              subtitle: Text(
                'Nothing is charged or stored. Use the test number '
                '4242 4242 4242 4242.',
              ),
            ),
          ),
          gap,
          TapformTextField.currency(
            label: 'Amount',
            isRequired: true,
            onAmountChanged: (value) => _amount = value,
          ),
          gap,
          TapformTextField.creditCard(
            label: 'Card number',
            isRequired: true,
            cardOptions: const TapformCardOptions(maskWhenUnfocused: true),
            onCardBrandChanged: (brand) => setState(() => _brand = brand),
            helperText:
                _brand == TapformCardBrand.unknown ? null : _brandName(_brand),
            validator: TapformValidators.creditCard('Check the card number'),
          ),
          gap,
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: TapformTextField(
                  label: 'Expiry (MM/YY)',
                  hintText: '12/30',
                  keyboardType: TextInputType.number,
                  autofillHints: const [AutofillHints.creditCardExpirationDate],
                  isRequired: true,
                  maxLength: 5,
                  validator: (value) =>
                      RegExp(r'^(0[1-9]|1[0-2])/\d\d$').hasMatch(value ?? '')
                          ? null
                          : 'Use MM/YY',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TapformTextField(
                  type: TapformTextFieldType.password,
                  label: 'CVC',
                  showPasswordToggle: false,
                  autofillHints: const [AutofillHints.creditCardSecurityCode],
                  keyboardType: TextInputType.number,
                  isRequired: true,
                  maxLength: 4,
                  validator: TapformValidators.pin(3, 'Enter the 3 digits'),
                ),
              ),
            ],
          ),
          gap,
          TapformTextField(
            label: 'Name on card',
            autofillHints: const [AutofillHints.creditCardName],
            textCapitalization: TextCapitalization.characters,
            isRequired: true,
          ),
          gap,
          TapformButton(
            label: 'Pay',
            isFullWidth: true,
            leadingIcon: const Icon(Icons.lock),
            onPressed: _submit,
          ),
        ],
      ),
    );
  }
}

/// Validation rules that change with another field.
class DynamicValidationForm extends StatefulWidget {
  /// Creates the dynamic validation demo.
  const DynamicValidationForm({super.key});

  @override
  State<DynamicValidationForm> createState() => _DynamicValidationFormState();
}

class _DynamicValidationFormState extends State<DynamicValidationForm> {
  final _formKey = GlobalKey<FormState>();
  String _contact = 'email';
  double? _discount;

  @override
  Widget build(BuildContext context) {
    const gap = SizedBox(height: 16);
    final email = _contact == 'email';
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'email', label: Text('Email me')),
              ButtonSegment(value: 'phone', label: Text('Call me')),
            ],
            selected: {_contact},
            onSelectionChanged: (s) => setState(() => _contact = s.single),
          ),
          gap,
          if (email)
            TapformTextField.email(
              key: const ValueKey('email'),
              label: 'Email',
              isRequired: true,
              validateOnChange: true,
              validator: TapformValidators.email('Enter a valid email'),
            )
          else
            TapformTextField.phone(
              key: const ValueKey('phone'),
              label: 'Phone',
              isRequired: true,
              validateOnChange: true,
              phoneOptions: const TapformPhoneOptions(
                initialCountry: TapformCountry.cambodia,
              ),
              validator: TapformValidators.phone('Enter a valid phone number'),
            ),
          gap,
          TapformTextField.percentage(
            label: 'Discount',
            helperText: 'Discounts over 50% show a warning',
            warningText: (_discount ?? 0) > 50
                ? 'That is a large discount. Are you sure?'
                : null,
            onPercentageChanged: (value) => setState(() => _discount = value),
          ),
          gap,
          TapformButton(
            label: 'Validate',
            isFullWidth: true,
            onPressed: () async {
              final valid = await TapformTextField.validateForm(_formKey);
              if (!context.mounted) return;
              showSubmitted(context, valid ? 'All valid' : 'Fix the errors');
            },
          ),
        ],
      ),
    );
  }
}

/// A one-time code step with resend and server-side verification.
class OtpForm extends StatefulWidget {
  /// Creates the OTP demo.
  const OtpForm({super.key});

  @override
  State<OtpForm> createState() => _OtpFormState();
}

class _OtpFormState extends State<OtpForm> {
  final _code = TextEditingController();
  String? _error;
  String? _success;
  bool _verifying = false;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _verify(String code) async {
    setState(() {
      _verifying = true;
      _error = null;
      _success = null;
    });
    await Future<void>.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;
    setState(() {
      _verifying = false;
      if (code == '123456') {
        _success = 'Code verified';
      } else {
        _error = 'That code is not right. Try 123456.';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TapformOtpField(
          label: 'Verification code',
          controller: _code,
          helperText: 'We sent a 6-digit code to +855 12 345 678 (fictional)',
          errorText: _error,
          successText: _success,
          enabled: !_verifying,
          onChanged: (_) {
            if (_error != null) setState(() => _error = null);
          },
          onCompleted: _verify,
        ),
        const SizedBox(height: 16),
        TapformButton(
          label: 'Verify',
          isFullWidth: true,
          isLoading: _verifying,
          onPressed: () => _verify(_code.text),
        ),
        TapformButton(
          label: 'Resend code',
          variant: TapformButtonVariant.text,
          isFullWidth: true,
          onPressed: () {
            _code.clear();
            setState(() {
              _error = null;
              _success = null;
            });
            showSubmitted(context, 'A new code was sent (demo only)');
          },
        ),
      ],
    );
  }
}

/// A PIN set-up step with confirmation.
class PinForm extends StatefulWidget {
  /// Creates the PIN demo.
  const PinForm({super.key});

  @override
  State<PinForm> createState() => _PinFormState();
}

class _PinFormState extends State<PinForm> {
  final _formKey = GlobalKey<FormState>();
  String _first = '';

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TapformPinField(
            label: 'New PIN',
            isRequired: true,
            variant: TapformTextFieldVariant.filled,
            onChanged: (value) => _first = value,
            validator: TapformValidators.pin(4, 'Enter all 4 digits'),
          ),
          const SizedBox(height: 16),
          TapformPinField(
            label: 'Confirm PIN',
            isRequired: true,
            variant: TapformTextFieldVariant.filled,
            validator: (value) =>
                value == _first ? null : 'The PINs do not match',
          ),
          const SizedBox(height: 16),
          TapformButton(
            label: 'Set PIN',
            isFullWidth: true,
            onPressed: () {
              if (_formKey.currentState!.validate()) {
                showSubmitted(context, 'PIN set (demo only, not stored)');
              }
            },
          ),
        ],
      ),
    );
  }
}

/// A profile editor using the date, dropdown, autocomplete and tags fields.
class ProfileForm extends StatefulWidget {
  /// Creates the profile demo.
  const ProfileForm({super.key});

  @override
  State<ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends State<ProfileForm> {
  final _formKey = GlobalKey<FormState>();

  static const _cities = [
    'Phnom Penh',
    'Siem Reap',
    'Battambang',
    'Kampot',
    'Sihanoukville',
    'Bangkok',
    'Hanoi',
    'Singapore',
    'Tokyo',
    'Sydney',
  ];

  /// A fake remote lookup with a short delay.
  static Future<Iterable<String>> _searchCities(String query) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    final q = query.toLowerCase();
    return _cities.where((c) => c.toLowerCase().contains(q));
  }

  @override
  Widget build(BuildContext context) {
    const gap = SizedBox(height: 16);
    final now = DateTime.now();
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TapformTextField(
            label: 'Display name',
            initialValue: 'Ada Lovelace',
            isRequired: true,
          ),
          gap,
          TapformDateField(
            label: 'Date of birth',
            isRequired: true,
            firstDate: DateTime(now.year - 120),
            lastDate: now,
            initialPickerDate: DateTime(now.year - 25),
          ),
          gap,
          const TapformTimeField(
            label: 'Preferred contact time',
            helperText: 'We will call around this time',
          ),
          gap,
          TapformDropdownField<String>(
            label: 'Language',
            isRequired: true,
            initialValue: 'km',
            items: const [
              TapformDropdownItem(value: 'km', label: 'ភាសាខ្មែរ (Khmer)'),
              TapformDropdownItem(value: 'en', label: 'English'),
              TapformDropdownItem(value: 'fr', label: 'Français'),
              TapformDropdownItem(value: 'th', label: 'ไทย (Thai)'),
              TapformDropdownItem(
                value: 'tlh',
                label: 'Klingon',
                subtitle: 'Not available yet',
                enabled: false,
              ),
            ],
          ),
          gap,
          TapformAutocompleteField<String>(
            label: 'City',
            hintText: 'Start typing a city',
            suggestionsBuilder: _searchCities,
          ),
          gap,
          const TapformTagsField<String>(
            label: 'Interests',
            hintText: 'Type and press Enter',
            initialValue: ['Design', 'Flutter'],
            maxTags: 6,
            suggestions: ['Music', 'Travel', 'Cooking', 'Photography'],
          ),
          gap,
          TapformTextField.multiline(
            label: 'Bio',
            maxLength: 160,
            showCounter: true,
          ),
          gap,
          TapformButton(
            label: 'Save profile',
            isFullWidth: true,
            onPressed: () {
              if (_formKey.currentState!.validate()) {
                showSubmitted(context, 'Profile saved (demo only)');
              }
            },
          ),
        ],
      ),
    );
  }
}

/// A product editor using currency, quantity, dropdown, tags and file
/// fields.
class ProductForm extends StatefulWidget {
  /// Creates the product demo.
  const ProductForm({super.key});

  @override
  State<ProductForm> createState() => _ProductFormState();
}

class _ProductFormState extends State<ProductForm> {
  final _formKey = GlobalKey<FormState>();
  int _stock = 10;

  @override
  Widget build(BuildContext context) {
    const gap = SizedBox(height: 16);
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TapformTextField(
            label: 'Product name',
            isRequired: true,
            variant: TapformTextFieldVariant.rounded,
          ),
          gap,
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Expanded(
                child: TapformTextField.currency(
                  label: 'Price',
                  variant: TapformTextFieldVariant.rounded,
                  isRequired: true,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TapformQuantityField(
                  label: 'Stock',
                  variant: TapformTextFieldVariant.rounded,
                  value: _stock,
                  max: 999,
                  onChanged: (value) => setState(() => _stock = value),
                ),
              ),
            ],
          ),
          gap,
          TapformDropdownField<String>.multiple(
            label: 'Categories',
            variant: TapformTextFieldVariant.rounded,
            searchable: true,
            multiValidator: (values) => (values ?? const []).isEmpty
                ? 'Choose at least one category'
                : null,
            items: const [
              TapformDropdownItem(value: 'home', label: 'Home'),
              TapformDropdownItem(value: 'office', label: 'Office'),
              TapformDropdownItem(value: 'outdoor', label: 'Outdoor'),
              TapformDropdownItem(value: 'kitchen', label: 'Kitchen'),
              TapformDropdownItem(value: 'travel', label: 'Travel'),
            ],
          ),
          gap,
          const TapformTagsField<String>(
            label: 'Keywords',
            variant: TapformTextFieldVariant.rounded,
            hintText: 'Comma separated',
          ),
          gap,
          TapformFileField(
            label: 'Images and documents',
            variant: TapformTextFieldVariant.rounded,
            picker: fakeFilePicker,
            allowMultiple: true,
            maxFiles: 4,
            allowedExtensions: const ['jpg', 'png', 'pdf'],
            maxFileSize: 5 * 1024 * 1024,
            helperText: 'JPG, PNG or PDF, up to 5 MB each '
                '(this demo offers a video to show the size check)',
          ),
          gap,
          TapformButton(
            label: 'Save product',
            isFullWidth: true,
            onPressed: () {
              if (_formKey.currentState!.validate()) {
                showSubmitted(context, 'Product saved (demo only)');
              }
            },
          ),
        ],
      ),
    );
  }
}
