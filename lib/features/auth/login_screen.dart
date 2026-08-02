import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_metrics.dart';
import '../../data/providers/auth_provider.dart';
import '../../shared/animations/staggered_reveal.dart';
import '../../shared/widgets/google_sign_in_button.dart';
import 'widgets/auth_scaffold.dart';
import 'widgets/google_account_sheet.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscure = true;
  bool _googleLoading = false;

  late final AnimationController _shakeController;

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(vsync: this, duration: const Duration(milliseconds: 480));
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _shakeController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    final ok = await ref.read(authProvider.notifier).login(
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );
    if (!ok) {
      _shakeController.forward(from: 0);
    }
  }

  Future<void> _continueWithGoogle() async {
    final picked = await showGoogleAccountSheet(context);
    if (!picked || !mounted) return;
    setState(() => _googleLoading = true);
    await ref.read(authProvider.notifier).signInWithGoogle();
    if (mounted) setState(() => _googleLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final theme = Theme.of(context);

    ref.listen(authProvider, (previous, next) {
      if (previous?.error == null && next.error != null) {
        _shakeController.forward(from: 0);
      }
    });

    return AuthScaffold(
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            StaggeredReveal(
              index: 0,
              child: Text('Welcome back', style: theme.textTheme.displaySmall),
            ),
            const SizedBox(height: 6),
            StaggeredReveal(
              index: 1,
              child: Text(
                'Log in to pick up where you left off.',
                style: theme.textTheme.bodyMedium?.copyWith(color: theme.textTheme.bodySmall?.color),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            StaggeredReveal(
              index: 2,
              child: TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'Email', prefixIcon: Icon(Icons.mail_outline_rounded)),
                validator: (value) => (value == null || !value.contains('@')) ? 'Enter a valid email' : null,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            StaggeredReveal(
              index: 3,
              child: AnimatedBuilder(
                animation: _shakeController,
                builder: (context, child) {
                  final t = _shakeController.value;
                  final offset = (t == 0 || t == 1) ? 0.0 : (16 * (1 - t)) * ((t * 24).floor().isEven ? 1 : -1);
                  return Transform.translate(offset: Offset(offset, 0), child: child);
                },
                child: TextFormField(
                  controller: _passwordController,
                  obscureText: _obscure,
                  decoration: InputDecoration(
                    labelText: 'Password',
                    prefixIcon: const Icon(Icons.lock_outline_rounded),
                    suffixIcon: IconButton(
                      icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                      onPressed: () => setState(() => _obscure = !_obscure),
                    ),
                  ),
                  validator: (value) => (value == null || value.length < 4) ? 'At least 4 characters' : null,
                  onFieldSubmitted: (_) => _submit(),
                ),
              ),
            ),
            AnimatedSize(
              duration: AppMotion.normal,
              curve: Curves.easeOut,
              child: authState.error != null
                  ? Padding(
                      padding: const EdgeInsets.only(top: AppSpacing.sm),
                      child: Text(
                        authState.error!,
                        style: theme.textTheme.bodySmall?.copyWith(color: AppColors.danger),
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
            const SizedBox(height: AppSpacing.sm),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Password reset link would be sent by the backend team.')),
                  );
                },
                child: const Text('Forgot password?'),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            StaggeredReveal(
              index: 4,
              child: ElevatedButton(
                onPressed: (authState.isSubmitting || _googleLoading) ? null : _submit,
                child: AnimatedSwitcher(
                  duration: AppMotion.fast,
                  child: authState.isSubmitting
                      ? const SizedBox(
                          key: ValueKey('loading'),
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2.4, color: Color(0xFF241704)),
                        )
                      : const Text('Log in', key: ValueKey('label')),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            StaggeredReveal(
              index: 5,
              child: Row(
                children: [
                  Expanded(child: Divider(color: theme.dividerColor)),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                    child: Text('or', style: theme.textTheme.bodySmall),
                  ),
                  Expanded(child: Divider(color: theme.dividerColor)),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            StaggeredReveal(
              index: 6,
              child: GoogleSignInButton(
                label: 'Sign in with Google',
                isLoading: _googleLoading,
                onPressed: (authState.isSubmitting || _googleLoading) ? null : _continueWithGoogle,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            StaggeredReveal(
              index: 7,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text("Don't have an account?", style: theme.textTheme.bodyMedium),
                  TextButton(
                    onPressed: () => context.go('/signup'),
                    child: const Text('Sign up'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
