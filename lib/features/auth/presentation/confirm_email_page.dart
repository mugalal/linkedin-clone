import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:project/features/auth/domain/auth_provider.dart';
import 'package:project/routes/app_routes.dart';
import 'package:vibration/vibration.dart';

final timerProvider = StateProvider<int>((ref) => 30);

class ConfirmEmailPage extends ConsumerStatefulWidget {
  final String email;
  final String password;

  const ConfirmEmailPage({
    super.key,
    required this.email,
    required this.password,
  });

  @override
  ConsumerState<ConfirmEmailPage> createState() => _ConfirmEmailPageState();
}

class _ConfirmEmailPageState extends ConsumerState<ConfirmEmailPage> {
  final TextEditingController _otpController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  bool _isValidOtp = true;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      startTimer();
      _focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _otpController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void startTimer() {
    ref.read(timerProvider.notifier).state = 30;
    Future.doWhile(() async {
      await Future.delayed(const Duration(seconds: 1));
      if (ref.read(timerProvider) > 0) {
        ref.read(timerProvider.notifier).state--;
        return true;
      }
      return false;
    });
  }

  Future<void> _verifyEmail() async {
    final token = _otpController.text.trim();

    if (token.isEmpty) {
      setState(() => _isValidOtp = false);
      if (await Vibration.hasVibrator() ?? false)
        Vibration.vibrate(duration: 200);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please paste the verification token")),
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      await ref.read(authProvider.notifier).verifyEmail(token);
      await ref
          .read(authProvider.notifier)
          .login(widget.email, widget.password);

      await ref.read(authProvider.notifier).rehydrateUser();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Email verified successfully!"),
          backgroundColor: Colors.green,
        ),
      );
      await Future.delayed(const Duration(milliseconds: 100));
      if (!mounted) return;

      Navigator.pushNamedAndRemoveUntil(context, AppRoutes.home, (_) => false);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "Verification failed. Please check your token and try again.",
          ),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _resendOTP() async {
    try {
      await ref
          .read(authProvider.notifier)
          .resendVerificationEmail(widget.email);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Verification link resent to your email"),
          backgroundColor: Colors.green,
        ),
      );

      startTimer();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Failed to resend link. Please try again later."),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final timer = ref.watch(timerProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 30),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "Linked",
                    style: GoogleFonts.roboto(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0077B5),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      "in",
                      style: GoogleFonts.roboto(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 40),
              Text(
                "Check your email",
                style: GoogleFonts.roboto(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                "We sent a verification link to ${widget.email}. You can also paste the token manually below.",
                style: GoogleFonts.roboto(fontSize: 16, color: Colors.black54),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 30),
              TextField(
                controller: _otpController,
                focusNode: _focusNode,
                maxLines: 3,
                style: GoogleFonts.roboto(fontSize: 14, color: Colors.black87),
                decoration: InputDecoration(
                  hintText: "Paste the token here...",
                  hintStyle: TextStyle(color: Colors.grey[400]),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                onChanged: (_) {
                  if (!_isValidOtp) setState(() => _isValidOtp = true);
                },
              ),
              const SizedBox(height: 20),
              if (timer > 0)
                Text(
                  "You can request a new email in ${timer}s",
                  style: GoogleFonts.roboto(fontSize: 14, color: Colors.grey),
                )
              else
                TextButton(
                  onPressed: _resendOTP,
                  child: Text(
                    "Didn't get it? Resend email",
                    style: GoogleFonts.roboto(
                      color: const Color(0xFF0077B5),
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              const Spacer(),
              ElevatedButton(
                onPressed:
                    _otpController.text.trim().isNotEmpty && !_isLoading
                        ? _verifyEmail
                        : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0077B5),
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 52),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(28),
                  ),
                ),
                child:
                    _isLoading
                        ? const CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        )
                        : Text(
                          "Verify",
                          style: GoogleFonts.roboto(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}
