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

class SignupScreen extends ConsumerStatefulWidget {
  const SignupScreen({super.key});

  @override
  ConsumerState<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends ConsumerState<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscure = true;
  bool _googleLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    await ref.read(authProvider.notifier).signUp(
          name: _nameController.text,
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );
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

    return AuthScaffold(
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            StaggeredReveal(index: 0, child: Text('Create your account', style: theme.textTheme.displaySmall)),
            const SizedBox(height: 6),
            StaggeredReveal(
              index: 1,
              child: Text(
                'One account, every device, no lost tasks.',
                style: theme.textTheme.bodyMedium?.copyWith(color: theme.textTheme.bodySmall?.color),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            StaggeredReveal(
              index: 2,
              child: TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Full name', prefixIcon: Icon(Icons.person_outline_rounded)),
                validator: (value) => (value == null || value.trim().isEmpty) ? 'Enter your name' : null,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            StaggeredReveal(
              index: 3,
              child: TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'Email', prefixIcon: Icon(Icons.mail_outline_rounded)),
                validator: (value) => (value == null || !value.contains('@')) ? 'Enter a valid email' : null,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            StaggeredReveal(
              index: 4,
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
            AnimatedSize(
              duration: AppMotion.normal,
              curve: Curves.easeOut,
              child: authState.error != null
                  ? Padding(
                      padding: const EdgeInsets.only(top: AppSpacing.sm),
                      child: Text(authState.error!, style: theme.textTheme.bodySmall?.copyWith(color: AppColors.danger)),
                    )
                  : const SizedBox.shrink(),
            ),
            const SizedBox(height: AppSpacing.lg),
            StaggeredReveal(
              index: 5,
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
                      : const Text('Create account', key: ValueKey('label')),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            StaggeredReveal(
              index: 6,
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
              index: 7,
              child: GoogleSignInButton(
                label: 'Sign up with Google',
                isLoading: _googleLoading,
                onPressed: (authState.isSubmitting || _googleLoading) ? null : _continueWithGoogle,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            StaggeredReveal(
              index: 8,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Already have an account?', style: theme.textTheme.bodyMedium),
                  TextButton(onPressed: () => context.go('/login'), child: const Text('Log in')),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
