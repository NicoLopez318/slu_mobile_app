import 'package:flutter/material.dart';

import 'shell.dart';
import 'style.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _username = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _signup = false,
      _hidden = true,
      _confirmHidden = true,
      _remember = false;

  @override
  void dispose() {
    for (final controller in [_email, _username, _password, _confirm]) {
      controller.dispose();
    }
    super.dispose();
  }

  void _toggle() => setState(() {
    _signup = !_signup;
    _form.currentState?.reset();
    _password.clear();
    _confirm.clear();
    _hidden = true;
    _confirmHidden = true;
  });

  void _submit() {
    if (!_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    // Prototype navigation only. Credentials are never stored or transmitted.
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const AppShell()),
    );
  }

  Future<void> _forgotPassword() async {
    final email = TextEditingController(text: _email.text);
    final form = GlobalKey<FormState>();
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Forgot password'),
        content: Form(
          key: form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Password reset will be available when your account service is connected.',
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: email,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'Email'),
                validator: _validateEmail,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Close'),
          ),
        ],
      ),
    );
    // Wait until the dialog route finishes disposing its fields.
    await Future<void>.delayed(const Duration(milliseconds: 300));
    email.dispose();
  }

  String? _validateEmail(String? value) {
    final email = (value ?? '').trim();
    if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email)) {
      return 'Enter a valid email address';
    }
    return null;
  }

  Widget _field(
    String label,
    TextEditingController controller, {
    bool password = false,
    bool confirm = false,
  }) {
    final hidden = confirm ? _confirmHidden : _hidden;
    return Padding(
      padding: EdgeInsets.only(
        bottom: label == 'Password' && !_signup ? 0 : 18,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 7),
          TextFormField(
            key: ValueKey(label),
            controller: controller,
            obscureText: password && hidden,
            autocorrect: !password,
            enableSuggestions: !password,
            keyboardType: label == 'Email'
                ? TextInputType.emailAddress
                : TextInputType.text,
            textInputAction: (confirm || (!_signup && password))
                ? TextInputAction.done
                : TextInputAction.next,
            onFieldSubmitted: (_) {
              if (confirm || (!_signup && password)) _submit();
            },
            style: const TextStyle(fontSize: 14),
            decoration: InputDecoration(
              hintText:
                  'Enter your ${confirm ? 'password' : label.toLowerCase()}',
              hintStyle: const TextStyle(color: Color(0xFF9B9FAF)),
              fillColor: Colors.transparent,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 19,
                vertical: 13,
              ),
              isDense: true,
              suffixIconConstraints: const BoxConstraints(
                minWidth: 46,
                minHeight: 46,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(9),
                borderSide: const BorderSide(color: Colors.white),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(9),
                borderSide: const BorderSide(color: Colors.white, width: 2),
              ),
              suffixIcon: password
                  ? IconButton(
                      tooltip: hidden ? 'Show $label' : 'Hide $label',
                      onPressed: () => setState(() {
                        if (confirm) {
                          _confirmHidden = !_confirmHidden;
                        } else {
                          _hidden = !_hidden;
                        }
                      }),
                      icon: Icon(
                        hidden
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        size: 19,
                        color: const Color(0xFF9B9FAF),
                      ),
                    )
                  : null,
            ),
            validator: (value) {
              if (label == 'Email') return _validateEmail(value);
              if (value == null || value.trim().isEmpty) {
                return '$label is required';
              }
              if (password && value.length < 8) {
                return 'Use at least 8 characters';
              }
              if (confirm && value != _password.text) {
                return 'Passwords do not match';
              }
              return null;
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Theme(
    data: appTheme.copyWith(
      textTheme: appTheme.textTheme.apply(fontFamily: 'Roboto'),
    ),
    child: Scaffold(
      backgroundColor: const Color(0xFF223D94),
      body: Stack(
        children: [
          Positioned.fill(child: CustomPaint(painter: _AuthBackground())),
          LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: 412,
                    minHeight: constraints.maxHeight,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 36),
                    child: Form(
                      key: _form,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const SizedBox(height: 83),
                          const Center(
                            child: UiArt(
                              'iserve-wordmark',
                              width: 124,
                              height: 40,
                            ),
                          ),
                          const SizedBox(height: 39),
                          Text(
                            _signup
                                ? 'Lead. Connect. Achieve.'
                                : 'Level Up Your Campus Journey',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontFamily: 'Roboto',
                              fontSize: 14,
                              height: 1.2,
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Designed to simplify student participation,\ncommunication, and campus engagement.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'Roboto',
                              fontSize: 13,
                              height: 2.3,
                              color: Color(0xFF9B9FAF),
                            ),
                          ),
                          SizedBox(height: _signup ? 35 : 104),
                          Text(
                            _signup ? 'Create your\nAccount' : 'Welcome\nBack',
                            style: const TextStyle(
                              fontFamily: 'Roboto',
                              fontSize: 33,
                              fontWeight: FontWeight.w700,
                              height: 1.08,
                              letterSpacing: -1.5,
                            ),
                          ),
                          SizedBox(height: _signup ? 13 : 22),
                          _field('Email', _email),
                          if (_signup) _field('Username', _username),
                          _field('Password', _password, password: true),
                          if (_signup)
                            _field(
                              'Confirm password',
                              _confirm,
                              password: true,
                              confirm: true,
                            ),
                          if (!_signup) ...[
                            Wrap(
                              alignment: WrapAlignment.spaceBetween,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: 12,
                              runSpacing: 3,
                              children: [
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    SizedBox(
                                      width: 15,
                                      height: 28,
                                      child: Checkbox(
                                        value: _remember,
                                        activeColor: orange,
                                        side: const BorderSide(
                                          color: Colors.white,
                                        ),
                                        onChanged: (value) => setState(
                                          () => _remember = value ?? false,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 5),
                                    const Flexible(
                                      child: Text(
                                        'Remember me',
                                        style: TextStyle(fontSize: 12),
                                      ),
                                    ),
                                  ],
                                ),
                                TextButton(
                                  onPressed: _forgotPassword,
                                  style: TextButton.styleFrom(
                                    foregroundColor: Colors.white,
                                    padding: EdgeInsets.zero,
                                  ),
                                  child: const Text(
                                    'Forgot Password',
                                    style: TextStyle(
                                      fontFamily: 'Roboto',
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 41),
                          ],
                          FilledButton(
                            onPressed: _submit,
                            style: FilledButton.styleFrom(
                              minimumSize: const Size(48, 48),
                              textStyle: const TextStyle(
                                fontFamily: 'Roboto',
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            child: Text(_signup ? 'Create Account' : 'Log in'),
                          ),
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 6.5),
                            child: Text(
                              'Or',
                              textAlign: TextAlign.center,
                              style: TextStyle(fontSize: 14),
                            ),
                          ),
                          OutlinedButton(
                            onPressed: () => notice(
                              context,
                              'Google sign-in needs your Google/Firebase account configuration.',
                            ),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: Colors.white),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              minimumSize: const Size(48, 48),
                            ),
                            child: const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                UiArt('google', width: 20, height: 21),
                                SizedBox(width: 20),
                                Flexible(
                                  child: Text(
                                    'Sign in with Google',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontFamily: 'Roboto',
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Flexible(
                                child: Text(
                                  _signup
                                      ? 'Already have an Account?'
                                      : 'Don’t have an Account?',
                                  style: const TextStyle(
                                    fontFamily: 'Roboto',
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                              TextButton(
                                onPressed: _toggle,
                                style: TextButton.styleFrom(
                                  minimumSize: const Size(32, 28),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                ),
                                child: Text(
                                  _signup ? 'Login' : 'Sign up',
                                  style: const TextStyle(
                                    fontFamily: 'Roboto',
                                    color: orange,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 25),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _AuthBackground extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, size.height * .123)
      ..cubicTo(
        size.width * .36,
        size.height * .151,
        size.width * .56,
        size.height * .234,
        size.width * .5,
        size.height * .354,
      )
      ..cubicTo(
        size.width * .47,
        size.height * .442,
        size.width * .23,
        size.height * .56,
        size.width * .226,
        size.height * .69,
      )
      ..cubicTo(
        size.width * .19,
        size.height * .86,
        size.width * .45,
        size.height * .901,
        size.width,
        size.height * .871,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = const Color(0xFF1B3485));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
