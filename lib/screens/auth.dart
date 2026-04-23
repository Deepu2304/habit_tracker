import 'package:flutter/material.dart';
import '../theme.dart';
import '../helpers.dart';
import '../widgets/buttons.dart';
import 'onboarding.dart';
import 'nav_shell.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});
  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _nameC = TextEditingController();
  final _emailC = TextEditingController();
  final _passC = TextEditingController();
  bool _obs = true, _loading = false;

  void _signUp() async {
    if (_nameC.text.isEmpty || _emailC.text.isEmpty || _passC.text.isEmpty)
      return;
    SoundEngine().tap();
    setState(() => _loading = true);
    HabifyTheme().setUser(_nameC.text.trim(), _emailC.text.trim());
    await Future.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;
    Navigator.of(context).pushReplacement(fadeRoute(const OnboardingFlow()));
  }

  @override
  void dispose() {
    _nameC.dispose();
    _emailC.dispose();
    _passC.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dark = HabifyTheme().isDarkContext(context);
    final th = HabifyTheme();
    return Scaffold(
      backgroundColor: th.surface(dark),
      appBar: habifyAppBar(context, ''),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 8),
              Text(
                'Create your\naccount',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                  color: th.textPri(dark),
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'It only takes a minute',
                style: TextStyle(fontSize: 15, color: th.textSec(dark)),
              ),
              const SizedBox(height: 36),
              InputField(
                ctrl: _nameC,
                label: 'Full name',
                hint: 'Your name',
                icon: Icons.person_outline_rounded,
              ),
              const SizedBox(height: 14),
              InputField(
                ctrl: _emailC,
                label: 'Email',
                hint: 'you@email.com',
                icon: Icons.mail_outline_rounded,
                type: TextInputType.emailAddress,
              ),
              const SizedBox(height: 14),
              InputField(
                ctrl: _passC,
                label: 'Password',
                hint: '8+ characters',
                icon: Icons.lock_outline_rounded,
                obs: _obs,
                suffix: IconButton(
                  icon: Icon(
                    _obs
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    color: th.textSec(dark),
                    size: 20,
                  ),
                  onPressed: () => setState(() => _obs = !_obs),
                ),
              ),
              const SizedBox(height: 28),
              PrimaryBtn(
                label: _loading ? 'Creating...' : 'Continue →',
                onTap: _loading ? null : _signUp,
              ),
              const SizedBox(height: 24),
              const OrDivider(),
              const SizedBox(height: 20),
              SocialBtn(
                label: 'Continue with Google',
                icon: '🔵',
                onTap: _signUp,
              ),
              const SizedBox(height: 10),
              SocialBtn(
                label: 'Continue with Apple',
                icon: '🍎',
                onTap: _signUp,
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailC = TextEditingController();
  final _passC = TextEditingController();
  bool _obs = true, _loading = false;

  void _login() async {
    SoundEngine().tap();
    setState(() => _loading = true);
    await Future.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;
    Navigator.of(
      context,
    ).pushAndRemoveUntil(fadeRoute(const NavShell()), (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    final dark = HabifyTheme().isDarkContext(context);
    final th = HabifyTheme();
    return Scaffold(
      backgroundColor: th.surface(dark),
      appBar: habifyAppBar(context, ''),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 8),
              Text(
                'Welcome\nback 👋',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                  color: th.textPri(dark),
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Sign in to continue your streak',
                style: TextStyle(fontSize: 15, color: th.textSec(dark)),
              ),
              const SizedBox(height: 36),
              InputField(
                ctrl: _emailC,
                label: 'Email',
                hint: 'you@email.com',
                icon: Icons.mail_outline_rounded,
                type: TextInputType.emailAddress,
              ),
              const SizedBox(height: 14),
              InputField(
                ctrl: _passC,
                label: 'Password',
                hint: 'Your password',
                icon: Icons.lock_outline_rounded,
                obs: _obs,
                suffix: IconButton(
                  icon: Icon(
                    _obs
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    color: th.textSec(dark),
                    size: 20,
                  ),
                  onPressed: () => setState(() => _obs = !_obs),
                ),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () {},
                  child: Text(
                    'Forgot password?',
                    style: TextStyle(color: HabifyTheme().accent, fontSize: 13),
                  ),
                ),
              ),
              PrimaryBtn(
                label: _loading ? 'Signing in...' : 'Sign In',
                onTap: _loading ? null : _login,
              ),
              const SizedBox(height: 24),
              const OrDivider(),
              const SizedBox(height: 20),
              SocialBtn(
                label: 'Continue with Google',
                icon: '🔵',
                onTap: _login,
              ),
              const SizedBox(height: 10),
              SocialBtn(
                label: 'Continue with Apple',
                icon: '🍎',
                onTap: _login,
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}
