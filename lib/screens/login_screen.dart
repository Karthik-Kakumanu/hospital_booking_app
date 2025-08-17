// lib/screens/login_screen.dart (FULLY CORRECTED)

import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:pinput/pinput.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;
import 'package:cloud_firestore/cloud_firestore.dart';
import '../providers/auth_provider.dart';
import 'admin/admin_login_screen.dart'; // Import for the admin login trigger

enum LoginStep { phone, otp, details }

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> with TickerProviderStateMixin {
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _otpController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _dobController = TextEditingController();
  final TextEditingController _weightController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;

  LoginStep _currentStep = LoginStep.phone;
  bool _isLoading = false;
  bool _isPhoneInputValid = false;
  String? _verificationId;
  User? _tempUser;
  String? _selectedGender;
  DateTime? _selectedDate;
  String _calculatedAge = '---';
  Timer? _resendTimer;
  int _resendCooldownSeconds = 60;
  bool _canResendOtp = false;
  late AnimationController _curveAnimationController;

  final Color _solidGreenBg = const Color(0xFFA5D6A7);
  final Color _vibrantAccentGreen = const Color(0xFF4CAF50);
  final Color _darkestGreenText = const Color(0xFF1B5E20);
  final Color _white = Colors.white;
  final Color _errorRed = const Color(0xFFB00020);
  final Color _lightGreyText = const Color(0xFF757575);
  final Color _paleGreenBg = const Color(0xFFE8F5E9);

  @override
  void initState() {
    super.initState();
    _phoneController.addListener(() {
      final isPhoneValid = _phoneController.text.trim().length == 10;
      if (isPhoneValid != _isPhoneInputValid) {
        if (mounted) setState(() => _isPhoneInputValid = isPhoneValid);
      }
    });
    _curveAnimationController = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200))..forward();
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _otpController.dispose();
    _nameController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _dobController.dispose();
    _weightController.dispose();
    _resendTimer?.cancel();
    _curveAnimationController.dispose();
    super.dispose();
  }

  void _handleError(String message) {
    String displayMessage = message;
    if (message.contains("invalid-verification-code")) {
      displayMessage = "The OTP you entered is incorrect. Please try again.";
    } else if (message.contains("network-request-failed")) {
      displayMessage = "Network error. Please check your connection.";
    }
    _showSnackBar(displayMessage, isError: true);
    if (mounted) setState(() => _isLoading = false);
  }

  Future<void> _sendOtp() async {
    if (!_isPhoneInputValid || _isLoading) return;
    setState(() => _isLoading = true);
    await _firebaseAuth.verifyPhoneNumber(
      phoneNumber: '+91${_phoneController.text.trim()}',
      verificationCompleted: (credential) async {
        _showSnackBar('Auto-verified! Signing you in...');
        _otpController.setText(credential.smsCode ?? "");
        await _processSignIn(credential);
      },
      verificationFailed: (e) => _handleError(e.message ?? e.code),
      codeSent: (verificationId, resendToken) {
        HapticFeedback.lightImpact();
        _showSnackBar('OTP sent to +91 ${_phoneController.text.trim()}');
        setState(() {
          _verificationId = verificationId;
          _isLoading = false;
          _currentStep = LoginStep.otp;
          _startResendTimer();
        });
      },
      codeAutoRetrievalTimeout: (id) => _verificationId = id,
      timeout: const Duration(seconds: 60),
    );
  }

  Future<void> _processSignIn(PhoneAuthCredential credential) async {
    try {
      final userCredential = await _firebaseAuth.signInWithCredential(credential);
      final user = userCredential.user;
      if (user != null) {
        final authProvider = Provider.of<AuthProvider>(context, listen: false);
        final userDoc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
        if (!userDoc.exists || userDoc.data()?['name'] == null) {
          setState(() {
            _tempUser = user;
            _isLoading = false;
            _currentStep = LoginStep.details;
          });
        } else {
          await authProvider.signInWithFirebase(user, null);
        }
      }
    } on FirebaseAuthException catch (e) {
      _handleError(e.message ?? e.code);
    } catch (e) {
      _handleError("An unexpected error occurred: ${e.toString()}");
    }
  }

  Future<void> _verifyOtp() async {
    if (_otpController.text.trim().length != 6 || _verificationId == null) return;
    setState(() => _isLoading = true);
    final credential = PhoneAuthProvider.credential(verificationId: _verificationId!, smsCode: _otpController.text.trim());
    await _processSignIn(credential);
  }

  Future<void> _registerUserDetails() async {
    if (!(_formKey.currentState?.validate() ?? false) || _tempUser == null) return;
    setState(() => _isLoading = true);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    try {
      final userDetails = {
        'name': _nameController.text.trim(),
        'address': _addressController.text.trim(),
        'city': _cityController.text.trim(),
        'dob': _selectedDate,
        'gender': _selectedGender,
        'weight': int.tryParse(_weightController.text.trim()),
      };
      await authProvider.signInWithFirebase(_tempUser!, userDetails);
    } catch (e) {
      _handleError("Failed to save details: ${e.toString()}");
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now().subtract(const Duration(days: 365 * 18)),
      firstDate: DateTime(1920),
      lastDate: DateTime.now(),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: ColorScheme.light(primary: _darkestGreenText, onPrimary: Colors.white, onSurface: _darkestGreenText),
          textButtonTheme: TextButtonThemeData(style: TextButton.styleFrom(foregroundColor: _darkestGreenText)),
        ),
        child: child!,
      ),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
        _dobController.text = DateFormat('dd MMMM yyyy').format(picked);
        final now = DateTime.now();
        int age = now.year - picked.year;
        if (now.month < picked.month || (now.month == picked.month && now.day < picked.day)) {
          age--;
        }
        _calculatedAge = age.toString();
      });
    }
  }

  void _startResendTimer() {
    _resendTimer?.cancel();
    setState(() { _canResendOtp = false; _resendCooldownSeconds = 60; });
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_resendCooldownSeconds > 1) {
        if (mounted) setState(() => _resendCooldownSeconds--);
      } else {
        timer.cancel();
        if (mounted) setState(() => _canResendOtp = true);
      }
    });
  }

  Future<void> _resendOtp() async {
    if (!_canResendOtp) return;
    _otpController.clear();
    await _sendOtp();
  }

  void _showSnackBar(String message, {bool isError = false}) {
    if (!mounted) return;
    HapticFeedback.vibrate();
    ScaffoldMessenger.of(context).removeCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(message, style: GoogleFonts.lato(fontWeight: FontWeight.bold, color: Colors.white)),
      backgroundColor: isError ? _errorRed : _darkestGreenText,
      behavior: SnackBarBehavior.floating,
      margin: const EdgeInsets.all(16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ));
  }

  // <<<--- FIX 1: Corrected the _maskPhoneNumber method ---
  String _maskPhoneNumber(String phone) {
    if (phone.length != 10) {
      return phone;
    } else {
      return '${phone.substring(0, 2)}••••••${phone.substring(phone.length - 2)}';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _white,
      body: Stack(
        children: [
          AnimatedBuilder(
            animation: _curveAnimationController,
            builder: (context, child) => _buildTopCurve(
              height: MediaQuery.of(context).size.height * 0.7,
              opacity: 0.5,
              curveOffset: 20 * (1 - _curveAnimationController.value),
            ),
          ),
          _buildTopCurve(height: MediaQuery.of(context).size.height * 0.7),
          SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Padding(
                padding: const EdgeInsets.only(top: 60, bottom: 40),
                child: Column(
                  children: [
                    _buildFormContainer(),
                    const SizedBox(height: 80),
                    _buildFoundersSection(),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFormContainer() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 30, spreadRadius: -10, offset: const Offset(0, 15))],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24.0),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 15.0, sigmaY: 15.0),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              decoration: BoxDecoration(
                color: _white.withOpacity(0.75),
                borderRadius: BorderRadius.circular(24.0),
                border: Border.all(color: _white.withOpacity(0.4), width: 1.5),
              ),
              child: Form(
                key: _formKey,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 400),
                  transitionBuilder: (child, animation) {
                    final inAnimation = Tween<Offset>(begin: Offset(child.key == const ValueKey('phone_view') ? -1.0 : 1.0, 0.0), end: Offset.zero).animate(CurvedAnimation(parent: animation, curve: Curves.easeInOutCubic));
                    return ClipRect(child: SlideTransition(position: inAnimation, child: FadeTransition(opacity: animation, child: child)));
                  },
                  child: _buildCurrentStepView(),
                ),
              ),
            ),
          ),
        ),
      ),
    ).animate().fadeIn(duration: 600.ms).slideY(begin: 0.2, curve: Curves.easeOutCubic);
  }

  Widget _buildCurrentStepView() {
    switch (_currentStep) {
      case LoginStep.phone: return _buildPhoneInputView();
      case LoginStep.otp: return _buildOtpInputView();
      case LoginStep.details: return _buildDetailsInputView();
    }
  }

  Widget _buildPhoneInputView() {
    return Column(
        key: const ValueKey('phone_view'),
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            onDoubleTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const AdminLoginScreen()),
              );
            },
            child: Text(
              "Enter Your Phone Number",
              style: GoogleFonts.montserrat(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: _darkestGreenText),
            ),
          ),
          const SizedBox(height: 8),
          Text("We'll send you a confirmation code",
              style: GoogleFonts.lato(fontSize: 15, color: _lightGreyText)),
          const SizedBox(height: 32),
          TextFormField(
            controller: _phoneController,
            keyboardType: TextInputType.phone,
            style: GoogleFonts.lato(fontSize: 18, color: _darkestGreenText, fontWeight: FontWeight.w600, letterSpacing: 2),
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            maxLength: 10,
            cursorColor: _vibrantAccentGreen,
            decoration: _getTextFieldDecoration(label: "10-Digit Mobile Number", icon: Icons.phone_android_rounded),
            validator: (v) => (v?.length ?? 0) < 10 ? "Please enter a valid 10-digit number" : null,
          ),
          const SizedBox(height: 24),
          _buildSubmitButton(onPressed: _sendOtp, text: 'Get OTP', isEnabled: _isPhoneInputValid),
        ]);
  }

  Widget _buildOtpInputView() {
    final defaultPinTheme = PinTheme(
      width: 50,
      height: 56,
      textStyle: GoogleFonts.lato(fontSize: 24, color: _darkestGreenText, fontWeight: FontWeight.bold),
      decoration: BoxDecoration(color: _darkestGreenText.withOpacity(0.05), borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.transparent)),
    );
    return Column(
        key: const ValueKey('otp_view'),
        mainAxisSize: MainAxisSize.min,
        children: [
          Text("Verify Your Identity", style: GoogleFonts.montserrat(fontSize: 22, fontWeight: FontWeight.bold, color: _darkestGreenText)),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text("Code sent to +91 ${_maskPhoneNumber(_phoneController.text.trim())}", style: GoogleFonts.lato(fontSize: 15, color: _lightGreyText)),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () { _otpController.clear(); setState(() => _currentStep = LoginStep.phone); },
                child: Text("(Change)", style: GoogleFonts.lato(fontSize: 14, color: _vibrantAccentGreen, fontWeight: FontWeight.w600, decoration: TextDecoration.underline, decorationColor: _vibrantAccentGreen)),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Pinput(
            controller: _otpController,
            length: 6,
            onCompleted: (pin) { HapticFeedback.heavyImpact(); _verifyOtp(); },
            defaultPinTheme: defaultPinTheme,
            focusedPinTheme: defaultPinTheme.copyWith(decoration: defaultPinTheme.decoration!.copyWith(border: Border.all(color: _vibrantAccentGreen, width: 2))),
            submittedPinTheme: defaultPinTheme.copyWith(decoration: defaultPinTheme.decoration!.copyWith(color: _paleGreenBg)),
          ),
          const SizedBox(height: 24),
          _buildSubmitButton(onPressed: _verifyOtp, text: 'Verify & Continue'),
          const SizedBox(height: 16),
          _buildResendOtpWidget(),
        ]);
  }

  Widget _buildDetailsInputView() {
    return Column(
      key: const ValueKey('details_view'),
      mainAxisSize: MainAxisSize.min,
      children: [
        Text("Complete Your Profile", style: GoogleFonts.montserrat(fontSize: 22, fontWeight: FontWeight.bold, color: _darkestGreenText)),
        const SizedBox(height: 8),
        Text("This helps us personalize your experience", style: GoogleFonts.lato(fontSize: 15, color: _lightGreyText)),
        const SizedBox(height: 24),
        ...[
          TextFormField(controller: _nameController, textCapitalization: TextCapitalization.words, decoration: _getTextFieldDecoration(label: "Full Name", icon: Icons.person_outline_rounded), validator: (v) => (v == null || v.trim().isEmpty) ? 'Please enter your name' : null,),
          const SizedBox(height: 16),
          TextFormField(controller: _addressController, textCapitalization: TextCapitalization.sentences, decoration: _getTextFieldDecoration(label: 'Address', icon: Icons.home_outlined), validator: (v) => (v == null || v.trim().isEmpty) ? 'Please enter your address' : null,),
          const SizedBox(height: 16),
          TextFormField(controller: _cityController, textCapitalization: TextCapitalization.words, decoration: _getTextFieldDecoration(label: 'City', icon: Icons.location_city_outlined), validator: (v) => (v == null || v.trim().isEmpty) ? 'Please enter your city' : null,),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: TextFormField(controller: _dobController, readOnly: true, onTap: () => _selectDate(context), decoration: _getTextFieldDecoration(label: "Date of Birth", icon: Icons.cake_outlined), validator: (v) => (v == null || v.isEmpty) ? 'Required' : null)),
              const SizedBox(width: 16),
              Expanded(child: TextFormField(key: ValueKey(_calculatedAge), initialValue: _calculatedAge, readOnly: true, decoration: _getTextFieldDecoration(label: "Age", icon: Icons.tag_faces_outlined))),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: DropdownButtonFormField<String>(value: _selectedGender, items: ['Male', 'Female', 'Other'].map((v) => DropdownMenuItem<String>(value: v, child: Text(v))).toList(), onChanged: (val) => setState(() => _selectedGender = val), decoration: _getTextFieldDecoration(label: "Gender", icon: Icons.wc_rounded), validator: (v) => v == null ? 'Required' : null)),
              const SizedBox(width: 16),
              Expanded(child: TextFormField(controller: _weightController, keyboardType: TextInputType.number, inputFormatters: [FilteringTextInputFormatter.digitsOnly], decoration: _getTextFieldDecoration(label: "Weight (kg)", icon: Icons.monitor_weight_outlined), validator: (v) => (v == null || v.isEmpty) ? 'Required' : null)),
            ],
          ),
        ].animate(interval: 80.ms).fadeIn(duration: 400.ms, delay: 200.ms).slideX(begin: 0.1),
        const SizedBox(height: 32),
        _buildSubmitButton(onPressed: _registerUserDetails, text: 'Start My Journey'),
      ],
    );
  }

  Widget _buildResendOtpWidget() {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      transitionBuilder: (child, animation) => FadeTransition(opacity: animation, child: child),
      child: _canResendOtp
          ? TextButton(key: const ValueKey('resend_button'), onPressed: _resendOtp, child: Text('Resend Code', style: GoogleFonts.lato(color: _vibrantAccentGreen, fontWeight: FontWeight.w600, fontSize: 14)))
          : Padding(key: const ValueKey('resend_timer'), padding: const EdgeInsets.symmetric(vertical: 8.0), child: Text('Resend in 0:${_resendCooldownSeconds.toString().padLeft(2, '0')}', style: GoogleFonts.lato(color: _lightGreyText, fontSize: 14))),
    );
  }

  Widget _buildFoundersSection() {
    return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text("Meet Our Founders", style: GoogleFonts.montserrat(fontSize: 20, fontWeight: FontWeight.bold, color: _darkestGreenText)),
              const SizedBox(height: 24),
              SizedBox(
                  height: 100,
                  width: 150,
                  child: Stack(children: [
                    _buildFounderAvatar(assetPath: 'assets/team/founder_two.png', alignment: Alignment.centerRight),
                    _buildFounderAvatar(assetPath: 'assets/team/founder_one.png', alignment: Alignment.centerLeft)
                  ])
              ).animate().scaleXY(delay: 100.ms, duration: 500.ms, begin: 0.8, curve: Curves.elasticOut), // <<<--- FIX 2: Added duration
              const SizedBox(height: 16),
              Text("The Visionaries Behind Our Mission", textAlign: TextAlign.center, style: GoogleFonts.lato(fontSize: 14, color: _lightGreyText)),
              const SizedBox(height: 12),
              Text("\"We started this journey with a simple belief: your time is precious...\"", textAlign: TextAlign.center, style: GoogleFonts.lato(fontSize: 13, fontStyle: FontStyle.italic, color: _darkestGreenText.withOpacity(0.8), height: 1.5)),
            ]
        )
    ).animate().fadeIn(delay: 300.ms, duration: 500.ms); // <<<--- FIX 3: Added duration
  }

  Widget _buildFounderAvatar({required String assetPath, required AlignmentGeometry alignment}) {
    return Align(
        alignment: alignment,
        child: Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(color: _white, shape: BoxShape.circle, border: Border.all(color: _darkestGreenText.withOpacity(0.5), width: 2), boxShadow: [BoxShadow(color: _darkestGreenText.withOpacity(0.1), blurRadius: 10, spreadRadius: 1)]),
            child: CircleAvatar(radius: 40, backgroundImage: AssetImage(assetPath), backgroundColor: _paleGreenBg, onBackgroundImageError: (_, __) {})
        )
    );
  }

  InputDecoration _getTextFieldDecoration({required String label, required IconData icon}) {
    return InputDecoration(
      counterText: "",
      labelText: label,
      prefixIcon: Icon(icon, color: _lightGreyText, size: 20),
      labelStyle: GoogleFonts.lato(color: _lightGreyText),
      floatingLabelStyle: GoogleFonts.lato(color: _darkestGreenText),
      filled: true,
      fillColor: _darkestGreenText.withOpacity(0.05),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: _vibrantAccentGreen, width: 2)),
      errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: _errorRed, width: 1.5)),
      focusedErrorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: _errorRed, width: 2)),
    );
  }

  Widget _buildSubmitButton({required VoidCallback onPressed, required String text, bool isEnabled = true}) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(backgroundColor: isEnabled ? _darkestGreenText : _lightGreyText, foregroundColor: _white, padding: const EdgeInsets.symmetric(vertical: 18), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), elevation: isEnabled ? 4 : 0, shadowColor: isEnabled ? _darkestGreenText.withOpacity(0.3) : Colors.transparent),
        onPressed: () { if (!_isLoading && isEnabled) onPressed(); },
        child: _isLoading ? const SizedBox(height: 22, width: 22, child: CircularProgressIndicator(strokeWidth: 3, color: Colors.white)) : Text(text, textAlign: TextAlign.center, style: GoogleFonts.montserrat(fontSize: 16, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildTopCurve({required double height, double opacity = 1.0, double curveOffset = 0.0}) {
    return ClipPath(
      clipper: _LoginScreenClipper(curveOffset: curveOffset),
      child: Container(height: height, decoration: BoxDecoration(color: _solidGreenBg.withOpacity(opacity))),
    );
  }
}

class _LoginScreenClipper extends CustomClipper<Path> {
  final double curveOffset;
  _LoginScreenClipper({this.curveOffset = 0.0});
  @override
  Path getClip(Size size) {
    var path = Path();
    path.lineTo(0, size.height * 0.8 + curveOffset);
    var controlPoint1 = Offset(size.width * 0.3, size.height * 0.9 + curveOffset);
    var controlPoint2 = Offset(size.width * 0.7, size.height * 0.7 + curveOffset);
    var endPoint = Offset(size.width, size.height * 0.8 + curveOffset);
    path.cubicTo(controlPoint1.dx, controlPoint1.dy, controlPoint2.dx, controlPoint2.dy, endPoint.dx, endPoint.dy);
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }
  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => true;
}