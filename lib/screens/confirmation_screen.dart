import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:async';
import '../constants/app_colors.dart';

class ConfirmationScreen extends StatefulWidget {
  final String? email;
  
  const ConfirmationScreen({super.key, this.email});

  @override
  State<ConfirmationScreen> createState() => _ConfirmationScreenState();
}

class _ConfirmationScreenState extends State<ConfirmationScreen>
    with SingleTickerProviderStateMixin {
  final List<TextEditingController> _codeControllers = 
      List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());
  
  int _timeLeft = 300; // 5 minutes
  Timer? _timer;
  bool _isVerifying = false;
  String? _message;
  bool _isSuccess = false;
  bool _canResend = false;

  late AnimationController _slideController;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.1),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _slideController, curve: Curves.easeOut));
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _slideController, curve: Curves.easeOut),
    );
    _slideController.forward();
    _startTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_timeLeft > 0) {
        setState(() {
          _timeLeft--;
        });
      } else {
        timer.cancel();
        setState(() {
          _canResend = true;
          _message = 'Code expired. Please request a new one.';
          _isSuccess = false;
        });
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _slideController.dispose();
    for (var controller in _codeControllers) {
      controller.dispose();
    }
    for (var node in _focusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  String get _formattedTime {
    final minutes = (_timeLeft ~/ 60).toString().padLeft(2, '0');
    final seconds = (_timeLeft % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  bool get _isCodeComplete {
    return _codeControllers.every((c) => c.text.isNotEmpty);
  }

  void _onCodeChanged(int index, String value) {
    if (value.isNotEmpty && index < 5) {
      _focusNodes[index + 1].requestFocus();
    }
    setState(() {});
  }

  void _onKeyDown(int index, KeyEvent event) {
    if (event is KeyDownEvent && 
        event.logicalKey == LogicalKeyboardKey.backspace &&
        _codeControllers[index].text.isEmpty &&
        index > 0) {
      _focusNodes[index - 1].requestFocus();
    }
  }

  void _handleVerify() async {
    if (!_isCodeComplete) return;
    
    setState(() {
      _isVerifying = true;
      _message = null;
    });

    final code = _codeControllers.map((c) => c.text).join();
    final email = widget.email;

    if (email == null || email.isEmpty) {
      setState(() {
        _isVerifying = false;
        _isSuccess = false;
        _message = 'Email address not found. Please go back and try again.';
      });
      return;
    }

    try {
      await Supabase.instance.client.auth.verifyOTP(
        type: OtpType.signup,
        email: email,
        token: code,
      );

      if (!mounted) return;
      setState(() {
        _isVerifying = false;
        _isSuccess = true;
        _message = 'Email verified successfully! Redirecting...';
      });

      // Brief pause so user sees success, then navigate
      await Future.delayed(const Duration(seconds: 1));
      if (mounted) {
        Navigator.of(context).pushReplacementNamed('/home');
      }
    } on AuthException catch (e) {
      if (!mounted) return;
      setState(() {
        _isVerifying = false;
        _isSuccess = false;
        _message = e.message;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isVerifying = false;
        _isSuccess = false;
        _message = 'Verification failed. Please try again.';
      });
    }
  }

  void _handleResend() async {
    final email = widget.email;
    if (email == null || email.isEmpty) return;

    setState(() {
      _canResend = false;
      _message = 'Sending new code...';
      _isSuccess = true;
    });

    try {
      await Supabase.instance.client.auth.resend(
        type: OtpType.signup,
        email: email,
      );
      if (!mounted) return;
      setState(() {
        _timeLeft = 300;
        _message = 'New code sent! Check your email.';
        _isSuccess = true;
        for (var controller in _codeControllers) {
          controller.clear();
        }
      });
      _focusNodes[0].requestFocus();
      _startTimer();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _canResend = true;
        _message = 'Failed to resend code. Please try again.';
        _isSuccess = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final email = widget.email ?? 
        ModalRoute.of(context)?.settings.arguments as String? ?? 
        'your.email@example.com';

    return Scaffold(
      backgroundColor: AppColors.porcelain,
      body: Stack(
        children: [
          _buildBackgroundShapes(),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: SlideTransition(
                  position: _slideAnimation,
                  child: FadeTransition(
                    opacity: _fadeAnimation,
                    child: _buildCard(email),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBackgroundShapes() {
    return Stack(
      children: [
        Positioned(
          top: -150,
          right: -100,
          child: Container(
            width: 300,
            height: 300,
            decoration: BoxDecoration(
              color: AppColors.turfGreen.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
          ),
        ),
        Positioned(
          bottom: -100,
          left: -50,
          child: Container(
            width: 200,
            height: 200,
            decoration: BoxDecoration(
              color: AppColors.amberFlame.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
          ),
        ),
        Positioned(
          top: MediaQuery.of(context).size.height * 0.5 - 75,
          left: -75,
          child: Container(
            width: 150,
            height: 150,
            decoration: BoxDecoration(
              color: AppColors.lightGold.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCard(String email) {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(maxWidth: 420),
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 40,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildIcon(),
          const SizedBox(height: 20),
          Text(
            'Verify Your Email',
            style: GoogleFonts.montserrat(
              fontSize: 26,
              fontWeight: FontWeight.w700,
              color: AppColors.evergreen,
            ),
          ),
          const SizedBox(height: 8),
          Text.rich(
            TextSpan(
              text: "We've sent a 6-digit verification code to\n",
              style: GoogleFonts.montserrat(
                fontSize: 14,
                color: const Color(0xFF666666),
                height: 1.6,
              ),
              children: [
                TextSpan(
                  text: email,
                  style: GoogleFonts.montserrat(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.turfGreen,
                  ),
                ),
              ],
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          if (_message != null) _buildMessage(),
          _buildCodeInputs(),
          const SizedBox(height: 20),
          _buildTimer(),
          const SizedBox(height: 24),
          _buildVerifyButton(),
          const SizedBox(height: 12),
          _buildResendButton(),
          const SizedBox(height: 20),
          _buildInfoBox(),
        ],
      ),
    );
  }

  Widget _buildIcon() {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: -10.0),
      duration: const Duration(seconds: 2),
      curve: Curves.easeInOut,
      builder: (context, value, child) {
        return Transform.translate(
          offset: Offset(0, value),
          child: child,
        );
      },
      child: Container(
        width: 100,
        height: 100,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.turfGreen, AppColors.amberFlame],
          ),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: AppColors.turfGreen.withValues(alpha: 0.3),
              blurRadius: 20,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: const Icon(
          Icons.email_outlined,
          size: 48,
          color: Colors.white,
        ),
      ),
    );
  }

  Widget _buildMessage() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: _isSuccess ? const Color(0xFFE8F5E9) : const Color(0xFFFFEBEE),
        border: Border.all(
          color: _isSuccess ? AppColors.turfGreen : const Color(0xFFF44336),
          width: 2,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            _isSuccess ? Icons.check_circle_outline : Icons.error_outline,
            color: _isSuccess ? AppColors.turfGreen : const Color(0xFFC33333),
            size: 18,
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              _message!,
              style: GoogleFonts.montserrat(
                fontSize: 14,
                color: _isSuccess ? AppColors.evergreen : const Color(0xFFC33333),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCodeInputs() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final available = constraints.maxWidth;
        final boxWidth = (available / 6) - 6;

        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(6, (index) {
            return Container(
              width: boxWidth,
              height: 52,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: _codeControllers[index].text.isNotEmpty
                      ? AppColors.turfGreen
                      : const Color(0xFFE0E0E0),
                  width: 2,
                ),
              ),
              child: Center(
                child: KeyboardListener(
                  focusNode: FocusNode(),
                  onKeyEvent: (event) => _onKeyDown(index, event),
                  child: TextField(
                    controller: _codeControllers[index],
                    focusNode: _focusNodes[index],
                    textAlign: TextAlign.center,
                    keyboardType: TextInputType.number,
                    maxLength: 1,
                    style: GoogleFonts.montserrat(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: AppColors.evergreen,
                    ),
                    decoration: const InputDecoration(
                      counterText: '',
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      contentPadding: EdgeInsets.zero,
                      isDense: true,
                    ),
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    onChanged: (value) => _onCodeChanged(index, value),
                  ),
                ),
              ),
            );
          }),
        );
      },
    );
  }

  Widget _buildTimer() {
    return Text.rich(
      TextSpan(
        text: 'Code expires in ',
        style: GoogleFonts.montserrat(fontSize: 14, color: const Color(0xFF666666)),
        children: [
          TextSpan(
            text: _formattedTime,
            style: GoogleFonts.montserrat(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.turfGreen,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVerifyButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _isCodeComplete && !_isVerifying ? _handleVerify : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.turfGreen,
          foregroundColor: Colors.white,
          disabledBackgroundColor: AppColors.turfGreen.withValues(alpha: 0.5),
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          elevation: 0,
        ),
        child: _isVerifying
            ? Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Verifying',
                    style: GoogleFonts.montserrat(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(width: 8),
                  const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  ),
                ],
              )
            : Text(
                'Verify Email',
                style: GoogleFonts.montserrat(fontSize: 16, fontWeight: FontWeight.w600),
              ),
      ),
    );
  }

  Widget _buildResendButton() {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        onPressed: _canResend ? _handleResend : null,
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.turfGreen,
          side: BorderSide(
            color: _canResend ? AppColors.turfGreen : const Color(0xFFE0E0E0),
            width: 2,
          ),
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        child: Text(
          'Resend Code',
          style: GoogleFonts.montserrat(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: _canResend ? AppColors.turfGreen : const Color(0xFF999999),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoBox() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8E1),
        border: Border.all(color: AppColors.amberFlame, width: 2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline, color: AppColors.evergreen, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Didn't receive the code?",
                  style: GoogleFonts.montserrat(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.evergreen,
                  ),
                ),
                Text(
                  'Check your spam folder or wait for the timer to expire to request a new code.',
                  style: GoogleFonts.montserrat(
                    fontSize: 13,
                    color: const Color(0xFF666666),
                    height: 1.6,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
