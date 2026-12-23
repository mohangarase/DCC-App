import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/utils/validators.dart';
import '../../providers/app_providers.dart';

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _mobileCtrl = TextEditingController();
  final _otpCtrl = TextEditingController();
  final _newPwCtrl = TextEditingController();

  bool _otpSent = false;
  bool _loading = false;
  String? _devOtpHint;

  @override
  void dispose() {
    _mobileCtrl.dispose();
    _otpCtrl.dispose();
    _newPwCtrl.dispose();
    super.dispose();
  }

  Future<void> _sendOtp() async {
    final mobileErr = Validators.mobile(_mobileCtrl.text);
    if (mobileErr != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(mobileErr)));
      return;
    }
    setState(() => _loading = true);
    try {
      final res = await ref.read(apiServiceProvider).forgotPassword(_mobileCtrl.text.trim());
      if (!mounted) return;
      setState(() {
        _otpSent = true;
        _devOtpHint = res.devOtp;
      });
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res.message)));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _resetPassword() async {
    if (_otpCtrl.text.trim().length != 6) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enter 6-digit OTP')));
      return;
    }
    final pwErr = Validators.password(_newPwCtrl.text);
    if (pwErr != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(pwErr)));
      return;
    }
    setState(() => _loading = true);
    try {
      await ref.read(apiServiceProvider).resetPassword(
            mobile: _mobileCtrl.text.trim(),
            otp: _otpCtrl.text.trim(),
            newPassword: _newPwCtrl.text,
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Password reset successful. Please login.')),
      );
      Navigator.pop(context);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Forgot Password')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Enter your registered mobile number to receive a 6-digit reset OTP.'),
            const SizedBox(height: 16),
            TextFormField(
              controller: _mobileCtrl,
              enabled: !_otpSent,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Mobile Number',
                prefixIcon: Icon(Icons.phone_android_rounded),
              ),
            ),
            if (_devOtpHint != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.indigo.shade50,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text('Dev Mode OTP: $_devOtpHint', style: const TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
            if (_otpSent) ...[
              const SizedBox(height: 16),
              TextFormField(
                controller: _otpCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: '6-Digit OTP',
                  prefixIcon: Icon(Icons.pin_rounded),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _newPwCtrl,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'New Password',
                  prefixIcon: Icon(Icons.lock_outline_rounded),
                ),
              ),
            ],
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _loading ? null : (_otpSent ? _resetPassword : _sendOtp),
              child: Text(_loading ? 'Please wait...' : (_otpSent ? 'Reset Password' : 'Send OTP')),
            ),
          ],
        ),
      ),
    );
  }
}
