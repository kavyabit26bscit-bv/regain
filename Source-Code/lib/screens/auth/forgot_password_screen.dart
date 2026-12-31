import 'package:material_ui/material_ui.dart';

import '../../providers/regain_id_controller.dart';
import '../../theme/app_theme.dart';
import '../../widgets/auth_backdrop.dart';
import '../../widgets/regain_id_logo.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({
    super.key,
    required this.controller,
    this.initialEmail = '',
  });

  final RegainIdController controller;
  final String initialEmail;

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _codeController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmController = TextEditingController();

  int _step = 0; // 0 = request code, 1 = verify & reset, 2 = done
  bool _obscurePassword = true;
  bool _isBusy = false;
  String? _errorMessage;
  String? _demoResetCode;

  @override
  void initState() {
    super.initState();
    _emailController.text = widget.initialEmail;
  }

  @override
  void dispose() {
    _emailController.dispose();
    _codeController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _sendCode() async {
    FocusScope.of(context).unfocus();
    setState(() {
      _errorMessage = null;
      _isBusy = true;
    });
    try {
      final result = await widget.controller.requestPasswordReset(
        email: _emailController.text,
      );
      if (!mounted) {
        return;
      }
      if (!result.success) {
        setState(() => _errorMessage = result.message);
        return;
      }
      setState(() {
        _demoResetCode = result.demoResetCode;
        _step = 1;
      });
    } finally {
      if (mounted) {
        setState(() => _isBusy = false);
      }
    }
  }

  Future<void> _resetPassword() async {
    FocusScope.of(context).unfocus();
    if (_passwordController.text != _confirmController.text) {
      setState(() => _errorMessage = 'Passwords do not match.');
      return;
    }

    setState(() {
      _errorMessage = null;
      _isBusy = true;
    });
    try {
      final result = await widget.controller.resetPassword(
        email: _emailController.text,
        code: _codeController.text,
        newPassword: _passwordController.text,
      );
      if (!mounted) {
        return;
      }
      if (!result.success) {
        setState(() => _errorMessage = result.message);
        return;
      }
      setState(() => _step = 2);
    } finally {
      if (mounted) {
        setState(() => _isBusy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthBackdrop(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 8, 20, 0),
            child: Row(
              children: [
                IconButton(
                  tooltip: 'Back to Sign In',
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(
                    Icons.arrow_back_rounded,
                    color: AppTheme.pureWhite,
                  ),
                ),
                const SizedBox(width: 4),
                const RegainIdLogo(size: 32, showGlow: false),
                const SizedBox(width: 10),
                const Text(
                  'Reset Password',
                  style: TextStyle(
                    color: AppTheme.pureWhite,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      color: AppTheme.charcoal,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: AppTheme.slateBorderDark),
                    ),
                    child: _step == 0
                        ? _buildRequestStep()
                        : _step == 1
                            ? _buildVerifyStep()
                            : _buildSuccessStep(),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRequestStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: AppTheme.electricBlue.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: AppTheme.electricBlue.withValues(alpha: 0.35),
              ),
            ),
            child: const Icon(
              Icons.mark_email_unread_outlined,
              color: Color(0xFF93C5FD),
              size: 28,
            ),
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'Forgot your password?',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppTheme.pureWhite,
            fontSize: 22,
            fontWeight: FontWeight.w900,
            letterSpacing: -0.4,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Enter your registered email to generate a 6-digit recovery code and reset your local password.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Color(0xFF94A3B8),
            fontSize: 13.5,
            height: 1.45,
          ),
        ),
        const SizedBox(height: 20),
        if (_errorMessage != null) ...[
          _buildErrorBanner(_errorMessage!),
          const SizedBox(height: 14),
        ],
        TextField(
          controller: _emailController,
          keyboardType: TextInputType.emailAddress,
          style: const TextStyle(color: AppTheme.pureWhite),
          decoration: authInputDecoration(
            label: 'Registered email',
            hint: 'you@example.com',
            prefixIcon: Icons.email_outlined,
          ),
        ),
        const SizedBox(height: 18),
        SizedBox(
          height: 50,
          child: FilledButton(
            onPressed: _isBusy ? null : _sendCode,
            style: FilledButton.styleFrom(
              backgroundColor: AppTheme.electricBlue,
              foregroundColor: AppTheme.pureWhite,
            ),
            child: _isBusy
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.2,
                      color: AppTheme.pureWhite,
                    ),
                  )
                : const Text(
                    'Send Reset Code',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
          ),
        ),
      ],
    );
  }

  Widget _buildVerifyStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Verify & set new password',
          style: TextStyle(
            color: AppTheme.pureWhite,
            fontSize: 21,
            fontWeight: FontWeight.w900,
            letterSpacing: -0.4,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Enter the 6-digit code for ${_emailController.text.trim()}.',
          style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13.5),
        ),
        const SizedBox(height: 14),
        if (_demoResetCode != null)
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.royalBlue.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: AppTheme.electricBlue.withValues(alpha: 0.45),
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.info_outline_rounded,
                  color: Color(0xFF93C5FD),
                  size: 18,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Offline demo code: $_demoResetCode\n(Production builds would email this code.)',
                    style: const TextStyle(
                      color: Color(0xFFDBEAFE),
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      height: 1.35,
                    ),
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 14),
        if (_errorMessage != null) ...[
          _buildErrorBanner(_errorMessage!),
          const SizedBox(height: 14),
        ],
        TextField(
          controller: _codeController,
          keyboardType: TextInputType.number,
          style: const TextStyle(
            color: AppTheme.pureWhite,
            letterSpacing: 3,
            fontWeight: FontWeight.w800,
          ),
          decoration: authInputDecoration(
            label: '6-digit verification code',
            hint: '123456',
            prefixIcon: Icons.pin_outlined,
          ),
        ),
        const SizedBox(height: 13),
        TextField(
          controller: _passwordController,
          obscureText: _obscurePassword,
          style: const TextStyle(color: AppTheme.pureWhite),
          decoration: authInputDecoration(
            label: 'New password',
            hint: 'At least 6 characters',
            prefixIcon: Icons.lock_outline_rounded,
            suffixIcon: IconButton(
              onPressed: () =>
                  setState(() => _obscurePassword = !_obscurePassword),
              icon: Icon(
                _obscurePassword
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
                color: const Color(0xFF94A3B8),
              ),
            ),
          ),
        ),
        const SizedBox(height: 13),
        TextField(
          controller: _confirmController,
          obscureText: _obscurePassword,
          style: const TextStyle(color: AppTheme.pureWhite),
          decoration: authInputDecoration(
            label: 'Confirm new password',
            hint: 'Re-enter new password',
            prefixIcon: Icons.lock_reset_rounded,
          ),
        ),
        const SizedBox(height: 18),
        SizedBox(
          height: 50,
          child: FilledButton(
            onPressed: _isBusy ? null : _resetPassword,
            style: FilledButton.styleFrom(
              backgroundColor: AppTheme.electricBlue,
              foregroundColor: AppTheme.pureWhite,
            ),
            child: _isBusy
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.2,
                      color: AppTheme.pureWhite,
                    ),
                  )
                : const Text(
                    'Reset Password',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
          ),
        ),
      ],
    );
  }

  Widget _buildSuccessStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: AppTheme.electricBlue.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.check_circle_rounded,
              color: AppTheme.electricBlue,
              size: 38,
            ),
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'Password updated',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppTheme.pureWhite,
            fontSize: 23,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Your local RegainID password has been reset. Sign in with your new password to access your cases.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Color(0xFF94A3B8),
            fontSize: 13.5,
            height: 1.45,
          ),
        ),
        const SizedBox(height: 22),
        SizedBox(
          height: 50,
          child: FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            style: FilledButton.styleFrom(
              backgroundColor: AppTheme.pureWhite,
              foregroundColor: AppTheme.obsidian,
            ),
            child: const Text(
              'Back to Sign In',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildErrorBanner(String message) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.danger.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppTheme.danger.withValues(alpha: 0.45),
        ),
      ),
      child: Text(
        message,
        style: const TextStyle(
          color: Color(0xFFFECACA),
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
