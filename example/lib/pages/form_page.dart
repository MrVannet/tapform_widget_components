import 'package:flutter/material.dart';
import 'package:tapform_widget_components/tapform_widget_components.dart';

/// A sign-up form showing validation and an async submit button.
class FormPage extends StatefulWidget {
  /// Creates the form page.
  const FormPage({super.key});

  @override
  State<FormPage> createState() => _FormPageState();
}

class _FormPageState extends State<FormPage> {
  final _formKey = GlobalKey<FormState>();
  final _password = TextEditingController();
  String? _serverError;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();
    await Future<void>.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Account created')),
    );
  }

  @override
  Widget build(BuildContext context) {
    const gap = SizedBox(height: 16);
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TapformTextField(
            label: 'Full name',
            autofillHints: const [AutofillHints.name],
            validator: TapformValidators.required('Enter your name'),
          ),
          gap,
          TapformTextField(
            type: TapformTextFieldType.email,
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
          TapformTextField(
            type: TapformTextFieldType.password,
            label: 'Password',
            controller: _password,
            helperText: 'At least 8 characters',
            validator: TapformValidators.compose([
              TapformValidators.required('Enter a password'),
              TapformValidators.minLength(8, 'Use at least 8 characters'),
            ]),
          ),
          gap,
          TapformTextField(
            type: TapformTextFieldType.password,
            label: 'Confirm password',
            validator: (value) =>
                value == _password.text ? null : 'Passwords do not match',
          ),
          gap,
          const TapformTextField(
            type: TapformTextFieldType.numeric,
            label: 'Age (optional)',
            maxLength: 3,
          ),
          gap,
          TapformButton(
            label: 'Create account',
            isFullWidth: true,
            onPressed: _submit,
          ),
          const SizedBox(height: 8),
          TapformButton(
            label: 'Reset',
            variant: TapformButtonVariant.text,
            isFullWidth: true,
            onPressed: () {
              _formKey.currentState!.reset();
              _password.clear();
            },
          ),
          TapformButton(
            label: 'Simulate "email taken" from server',
            variant: TapformButtonVariant.text,
            isFullWidth: true,
            onPressed: () => setState(
                () => _serverError = 'This email is already registered'),
          ),
        ],
      ),
    );
  }
}
