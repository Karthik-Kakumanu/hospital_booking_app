import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AuthScreen extends StatefulWidget {
  final bool firebaseReady;
  final VoidCallback onDemoMode;
  final ValueChanged<String> onAuthenticated;

  const AuthScreen({
    super.key,
    required this.firebaseReady,
    required this.onDemoMode,
    required this.onAuthenticated,
  });

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _phone = TextEditingController();
  final _otp = TextEditingController();

  bool _register = false;
  bool _phoneMode = false;
  bool _otpMode = false;
  bool _obscure = true;
  bool _busy = false;
  String? _verificationId;
  int? _resendToken;
  int _secondsRemaining = 0;
  Timer? _resendTimer;
  ConfirmationResult? _webConfirmationResult;

  @override
  void dispose() {
    _resendTimer?.cancel();
    _email.dispose();
    _password.dispose();
    _phone.dispose();
    _otp.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 430),
              child: _otpMode ? _buildOtpView() : _buildSignInView(),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSignInView() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _brandMark(),
        const SizedBox(height: 28),
        Text(
          _phoneMode
              ? 'Sign in with your mobile number'
              : (_register
                  ? 'Create your care account'
                  : 'Welcome to MediKonn'),
          style: Theme.of(context)
              .textTheme
              .headlineMedium
              ?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        Text(_phoneMode
            ? 'We will send a one-time password to verify your number.'
            : 'Book trusted doctors and manage your appointments with confidence.'),
        const SizedBox(height: 28),
        if (_phoneMode) _buildPhoneField() else ..._buildEmailFields(),
        const SizedBox(height: 18),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: widget.firebaseReady && !_busy
                ? (_phoneMode ? _sendOtp : _submitEmail)
                : null,
            child: _busy
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(_phoneMode
                    ? 'Send verification code'
                    : (_register ? 'Create account' : 'Sign in')),
          ),
        ),
        if (!widget.firebaseReady) _firebaseUnavailableNotice(),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: widget.onDemoMode,
            icon: const Icon(Icons.offline_bolt_outlined),
            label: const Text('Continue in offline demo mode'),
          ),
        ),
        const SizedBox(height: 8),
        Center(
          child: TextButton(
            onPressed: _busy
                ? null
                : () => setState(() {
                      _phoneMode = !_phoneMode;
                      _otp.clear();
                    }),
            child: Text(_phoneMode
                ? 'Use email and password instead'
                : 'Use mobile number instead'),
          ),
        ),
        if (!_phoneMode) ...[
          Center(
            child: TextButton(
              onPressed: () => setState(() => _register = !_register),
              child: Text(_register
                  ? 'Already have an account? Sign in'
                  : 'New to MediKonn? Create an account'),
            ),
          ),
          if (!_register)
            Align(
              alignment: Alignment.center,
              child: TextButton(
                onPressed:
                    widget.firebaseReady && !_busy ? _forgotPassword : null,
                child: const Text('Forgot password?'),
              ),
            ),
        ],
      ],
    );
  }

  List<Widget> _buildEmailFields() {
    return [
      TextField(
        controller: _email,
        keyboardType: TextInputType.emailAddress,
        decoration: const InputDecoration(
          labelText: 'Email address',
          prefixIcon: Icon(Icons.mail_outline),
        ),
      ),
      const SizedBox(height: 14),
      TextField(
        controller: _password,
        obscureText: _obscure,
        decoration: InputDecoration(
          labelText: 'Password',
          prefixIcon: const Icon(Icons.lock_outline),
          suffixIcon: IconButton(
            onPressed: () => setState(() => _obscure = !_obscure),
            icon: Icon(_obscure
                ? Icons.visibility_outlined
                : Icons.visibility_off_outlined),
          ),
        ),
      ),
    ];
  }

  Widget _buildPhoneField() {
    return TextField(
      controller: _phone,
      keyboardType: TextInputType.phone,
      maxLength: 10,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      decoration: const InputDecoration(
        labelText: 'Mobile number',
        hintText: '9876543210',
        prefixText: '+91 ',
        prefixIcon: Icon(Icons.phone_outlined),
        counterText: '',
      ),
    );
  }

  Widget _buildOtpView() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        IconButton(
          onPressed: _busy ? null : _backToPhone,
          icon: const Icon(Icons.arrow_back),
          padding: EdgeInsets.zero,
        ),
        const SizedBox(height: 20),
        _brandMark(),
        const SizedBox(height: 28),
        Text(
          'Verify your mobile number',
          style: Theme.of(context)
              .textTheme
              .headlineMedium
              ?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        Text('Enter the 6-digit code sent to +91 ${_phone.text}.'),
        const SizedBox(height: 28),
        TextField(
          controller: _otp,
          autofocus: true,
          keyboardType: TextInputType.number,
          textAlign: TextAlign.center,
          maxLength: 6,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          style: const TextStyle(fontSize: 26, letterSpacing: 12),
          decoration: const InputDecoration(
            labelText: 'Verification code',
            counterText: '',
          ),
          onSubmitted: (_) => _verifyOtp(),
        ),
        const SizedBox(height: 18),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: _busy || _otp.text.length != 6 ? null : _verifyOtp,
            child: _busy
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Verify and continue'),
          ),
        ),
        const SizedBox(height: 14),
        Center(
          child: TextButton(
            onPressed: _secondsRemaining == 0 && !_busy ? _sendOtp : null,
            child: Text(_secondsRemaining == 0
                ? 'Resend code'
                : 'Resend code in ${_secondsRemaining}s'),
          ),
        ),
      ],
    );
  }

  Widget _brandMark() {
    return Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        color: const Color(0xFFDDF4F0),
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Icon(
        Icons.favorite_rounded,
        color: Color(0xFF087F75),
        size: 34,
      ),
    );
  }

  Widget _firebaseUnavailableNotice() {
    return Container(
      margin: const EdgeInsets.only(top: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF7E6),
        borderRadius: BorderRadius.circular(14),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline, color: Color(0xFF9B6800)),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Firebase is not configured for this build. Use the isolated offline demo with synthetic data.',
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _submitEmail() async {
    final email = _email.text.trim();
    final password = _password.text;
    if (!email.contains('@') || password.length < 6) {
      _showMessage(
          'Enter a valid email and a password of at least 6 characters.');
      return;
    }
    setState(() => _busy = true);
    try {
      final credential = _register
          ? await FirebaseAuth.instance
              .createUserWithEmailAndPassword(email: email, password: password)
          : await FirebaseAuth.instance
              .signInWithEmailAndPassword(email: email, password: password);
      if (credential.user != null && mounted) {
        widget.onAuthenticated(credential.user!.email ?? email);
      }
    } on FirebaseAuthException catch (error) {
      _showMessage(_friendlyAuthError(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _sendOtp() async {
    final digits = _phone.text.trim();
    if (!RegExp(r'^[6-9][0-9]{9}$').hasMatch(digits)) {
      _showMessage('Enter a valid Indian mobile number with 10 digits.');
      return;
    }
    setState(() => _busy = true);
    final phoneNumber = '+91$digits';
    try {
      if (kIsWeb) {
        _webConfirmationResult =
            await FirebaseAuth.instance.signInWithPhoneNumber(phoneNumber);
        if (mounted) _showOtpStep();
      } else {
        await FirebaseAuth.instance.verifyPhoneNumber(
          phoneNumber: phoneNumber,
          timeout: const Duration(seconds: 60),
          forceResendingToken: _resendToken,
          verificationCompleted: (credential) async {
            await _completePhoneCredential(credential);
          },
          verificationFailed: (error) {
            if (mounted) {
              setState(() => _busy = false);
              _showMessage(_friendlyAuthError(error));
            }
          },
          codeSent: (verificationId, resendToken) {
            if (!mounted) return;
            _verificationId = verificationId;
            _resendToken = resendToken;
            _showOtpStep();
          },
          codeAutoRetrievalTimeout: (verificationId) {
            _verificationId = verificationId;
          },
        );
      }
    } on FirebaseAuthException catch (error) {
      if (mounted) {
        setState(() => _busy = false);
        _showMessage(_friendlyAuthError(error));
      }
    } catch (_) {
      if (mounted) {
        setState(() => _busy = false);
        _showMessage(
            'Unable to send the code. Check your connection and try again.');
      }
    }
  }

  Future<void> _verifyOtp() async {
    final code = _otp.text.trim();
    if (code.length != 6) {
      _showMessage('Enter the 6-digit verification code.');
      return;
    }
    setState(() => _busy = true);
    try {
      if (kIsWeb) {
        final confirmation = _webConfirmationResult;
        if (confirmation == null) {
          throw FirebaseAuthException(code: 'missing-verification');
        }
        final credential = await confirmation.confirm(code);
        if (credential.user != null && mounted) {
          widget.onAuthenticated(
              credential.user!.phoneNumber ?? '+91${_phone.text}');
        }
      } else {
        final verificationId = _verificationId;
        if (verificationId == null) {
          throw FirebaseAuthException(code: 'missing-verification');
        }
        final credential = PhoneAuthProvider.credential(
          verificationId: verificationId,
          smsCode: code,
        );
        await _completePhoneCredential(credential);
      }
    } on FirebaseAuthException catch (error) {
      if (mounted) {
        setState(() => _busy = false);
        _showMessage(_friendlyAuthError(error));
      }
    } catch (_) {
      if (mounted) {
        setState(() => _busy = false);
        _showMessage('The code is invalid or expired. Request a new code.');
      }
    }
  }

  Future<void> _completePhoneCredential(PhoneAuthCredential credential) async {
    try {
      final result =
          await FirebaseAuth.instance.signInWithCredential(credential);
      if (result.user != null && mounted) {
        widget.onAuthenticated(result.user!.phoneNumber ?? '+91${_phone.text}');
      }
    } on FirebaseAuthException catch (error) {
      if (mounted) _showMessage(_friendlyAuthError(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _showOtpStep() {
    _resendTimer?.cancel();
    _otp.clear();
    setState(() {
      _busy = false;
      _otpMode = true;
      _secondsRemaining = 60;
    });
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_secondsRemaining <= 1) {
        timer.cancel();
        setState(() => _secondsRemaining = 0);
      } else {
        setState(() => _secondsRemaining--);
      }
    });
  }

  void _backToPhone() {
    _resendTimer?.cancel();
    setState(() {
      _otpMode = false;
      _busy = false;
      _verificationId = null;
      _webConfirmationResult = null;
    });
  }

  Future<void> _forgotPassword() async {
    final email = _email.text.trim();
    if (!email.contains('@')) {
      _showMessage('Enter your email address first.');
      return;
    }
    setState(() => _busy = true);
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
      _showMessage('Password reset email sent.');
    } on FirebaseAuthException catch (error) {
      _showMessage(_friendlyAuthError(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _friendlyAuthError(FirebaseAuthException error) {
    switch (error.code) {
      case 'invalid-verification-code':
        return 'The verification code is invalid. Please try again.';
      case 'session-expired':
      case 'code-expired':
        return 'This verification code has expired. Request a new code.';
      case 'too-many-requests':
        return 'Too many attempts. Please wait and try again later.';
      case 'quota-exceeded':
        return 'SMS quota exceeded for this Firebase project. Try again later.';
      case 'billing-not-enabled':
      case 'operation-not-allowed':
        return 'Phone authentication is not enabled for this Firebase project. Enable Phone sign-in or use a Firebase fictional test number.';
      case 'network-request-failed':
        return 'Network error. Check your connection and try again.';
      case 'captcha-check-failed':
        return 'Security verification failed. Refresh and try again.';
      case 'invalid-phone-number':
        return 'Enter a valid Indian mobile number.';
      case 'email-already-in-use':
        return 'An account already exists for this email address.';
      case 'user-not-found':
      case 'wrong-password':
        return 'The email or password is incorrect.';
      default:
        return error.message ?? 'Authentication failed. Please try again.';
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}
