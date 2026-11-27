import 'package:flutter/material.dart';
import '../core/validators.dart';
import '../core/widgets/custom_button.dart';
import '../core/widgets/custom_text_field.dart';
import 'main_navigation.dart';
import 'forgot_password.dart';
import '../providers/auth_provider.dart';
import 'package:provider/provider.dart';
import '../providers/settings_provider.dart';
import '../providers/games_provider.dart';
import '../providers/sessions_provider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _signInFormKey = GlobalKey<FormState>();
  final _signUpFormKey = GlobalKey<FormState>();

  bool isSignIn = true;
  bool get _isLoading => context.watch<AuthProvider>().isLoading;
  String? get _errorMessage => context.watch<AuthProvider>().error;

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _signUpEmailController = TextEditingController();
  final _signUpPasswordController = TextEditingController();
  final _signUpConfirmPasswordController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _emailController.text = context.read<SettingsProvider>().lastEmail;
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _signUpEmailController.dispose();
    _signUpPasswordController.dispose();
    _signUpConfirmPasswordController.dispose();
    super.dispose();
  }

  void _switchTab(bool signIn) {
    setState(() {
      isSignIn = signIn;
      context.read<AuthProvider>().clearError();
      _emailController.text = context.read<SettingsProvider>().lastEmail;
      _passwordController.clear();
      _signUpEmailController.clear();
      _signUpPasswordController.clear();
      _signUpConfirmPasswordController.clear();
    });
  }

  Future<void> _handleSignIn() async {
    if (!_signInFormKey.currentState!.validate()) return;
    final email = _emailController.text.trim();
    final ok = await context.read<AuthProvider>().signIn(email, _passwordController.text);
    if (!ok || !mounted) return;
    await context.read<SettingsProvider>().saveLastEmail(email);
    if (!mounted) return;
    context.read<GamesProvider>().load();
    context.read<SessionsProvider>().load();
    Navigator.pushReplacement(
        context, MaterialPageRoute(builder: (_) => const MainNavigationScreen()));
  }

  Future<void> _handleSignUp() async {
    if (!_signUpFormKey.currentState!.validate()) return;
    final email = _signUpEmailController.text.trim();
    final ok = await context.read<AuthProvider>().signUp(email, _signUpPasswordController.text);
    if (!ok || !mounted) return;
    await context.read<SettingsProvider>().saveLastEmail(email);
    if (!mounted) return;
    context.read<GamesProvider>().load();
    context.read<SessionsProvider>().load();
    Navigator.pushReplacement(
        context, MaterialPageRoute(builder: (_) => const MainNavigationScreen()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.only(top: 80, bottom: 24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.blue.shade100, Colors.blue.shade50],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              child: Column(
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: const Color(0xFF1565C0),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(Icons.casino_outlined,
                        color: Colors.white, size: 32),
                  ),
                  const SizedBox(height: 12),
                  const Text('BoardGame Tracker',
                      style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87)),
                  const SizedBox(height: 4),
                  Text(
                    isSignIn ? 'Sign in to continue' : 'Create your account',
                    style:
                    TextStyle(fontSize: 13, color: Colors.grey.shade600),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding:
                const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          _tab('Sign In', isSignIn, () => _switchTab(true)),
                          _tab('Sign Up', !isSignIn, () => _switchTab(false)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    if (isSignIn) _buildSignInForm() else _buildSignUpForm(),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Text(
                'By continuing, you agree to our Terms & Privacy Policy',
                style: TextStyle(fontSize: 11, color: Colors.grey.shade400),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tab(String label, bool selected, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: _isLoading ? null : onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            boxShadow: selected
                ? [
              BoxShadow(
                  color: Colors.black.withOpacity(0.05), blurRadius: 4)
            ]
                : [],
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: selected ? const Color(0xFF1565C0) : Colors.grey,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _errorBox() {
    if (_errorMessage == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        children: [
          const Icon(Icons.error, color: Colors.red, size: 16),
          const SizedBox(width: 6),
          Expanded(
            child: Text(_errorMessage!,
                style: const TextStyle(color: Colors.red, fontSize: 12)),
          ),
        ],
      ),
    );
  }

  Widget _buildSignInForm() {
    return Form(
      key: _signInFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomTextField(
            controller: _emailController,
            hintText: 'Email address',
            prefixIcon: Icons.mail_outline,
            keyboardType: TextInputType.emailAddress,
            hasError: _errorMessage != null,
            validator: Validators.email,
          ),
          const SizedBox(height: 12),
          CustomTextField(
            controller: _passwordController,
            hintText: 'Password',
            prefixIcon: Icons.lock_outline,
            isPassword: true,
            hasError: _errorMessage != null,
            validator: Validators.password,
          ),
          _errorBox(),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    settings: const RouteSettings(name: 'ForgotPassword'),
                    builder: (_) => const ForgotPasswordScreen(),
                  ),
                );
              },
              style: TextButton.styleFrom(padding: EdgeInsets.zero),
              child: const Text(
                'Forgot Password?',
                style: TextStyle(
                  color: Color(0xFF1565C0),
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          CustomButton(
            text: 'Sign In',
            isLoading: _isLoading,
            onPressed: _isLoading ? null : _handleSignIn,
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(child: Divider(color: Colors.grey.shade300)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text('or',
                    style:
                    TextStyle(color: Colors.grey.shade400, fontSize: 12)),
              ),
              Expanded(child: Divider(color: Colors.grey.shade300)),
            ],
          ),
          const SizedBox(height: 20),
          CustomButton(
            text: 'Sign Up',
            isOutlined: true,
            onPressed: _isLoading ? null : () => _switchTab(false),
          ),
        ],
      ),
    );
  }

  Widget _buildSignUpForm() {
    return Form(
      key: _signUpFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomTextField(
            controller: _signUpEmailController,
            hintText: 'Email address',
            prefixIcon: Icons.mail_outline,
            keyboardType: TextInputType.emailAddress,
            validator: Validators.email,
          ),
          const SizedBox(height: 12),
          CustomTextField(
            controller: _signUpPasswordController,
            hintText: 'Password',
            prefixIcon: Icons.lock_outline,
            isPassword: true,
            validator: Validators.password,
          ),
          const SizedBox(height: 12),
          CustomTextField(
            controller: _signUpConfirmPasswordController,
            hintText: 'Confirm password',
            prefixIcon: Icons.lock_outline,
            isPassword: true,
            validator:
            Validators.confirm(() => _signUpPasswordController.text),
          ),
          _errorBox(),
          const SizedBox(height: 24),
          CustomButton(
            text: 'Create Account',
            isLoading: _isLoading,
            onPressed: _isLoading ? null : _handleSignUp,
          ),
        ],
      ),
    );
  }
}