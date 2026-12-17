import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:matcha_and_strawberry/core/services/supabase_provider.dart';
import 'package:matcha_and_strawberry/core/theme/app_palette.dart';
import 'package:matcha_and_strawberry/core/widgets/companion_dialogue_box.dart';
import 'package:matcha_and_strawberry/core/widgets/mascot_avatar.dart';
import 'package:matcha_and_strawberry/core/widgets/pixel_button.dart';
import 'package:matcha_and_strawberry/core/widgets/pixel_frame_card.dart';
import 'package:matcha_and_strawberry/core/widgets/stationery_background.dart';
import 'package:matcha_and_strawberry/core/widgets/washi_badge.dart';
import 'package:matcha_and_strawberry/features/auth/presentation/auth_controller.dart';

/// Cozy Japanese-stationery authentication screen (Sign In / Create Account).
class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({super.key});

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isSignUp = false;
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    final controller = ref.read(sessionControllerProvider.notifier);
    final error = _isSignUp
        ? await controller.signUp(
            email: _emailController.text,
            password: _passwordController.text,
          )
        : await controller.signIn(
            email: _emailController.text,
            password: _passwordController.text,
          );

    if (!mounted) return;
    setState(() {
      _isSubmitting = false;
      _errorMessage = error;
    });
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final isSupabaseReady = ref.watch(isSupabaseInitializedProvider);

    return Scaffold(
      body: StationeryBackground(
        showMarginRule: true,
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(40, 24, 20, 32),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            'Matcha &\nStrawberry',
                            style: textTheme.headlineLarge,
                          ),
                        ),
                        WashiBadge(
                          label: isSupabaseReady ? 'CLOUD SYNC' : 'PREVIEW',
                          backgroundColor: isSupabaseReady
                              ? palette.cardMatcha
                              : palette.accentStrawberry,
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    CompanionDialogueBox(
                      mascot: _isSignUp
                          ? MascotKind.strawberry
                          : MascotKind.matcha,
                      statusLabel: _isSignUp ? 'New notebook' : 'Welcome back',
                      message: _isSignUp
                          ? 'Let\'s set up your cozy planner! Create an account so your tasks and check-ins stay synced.'
                          : 'Ready to organize your day at a gentle pace? Sign in to open your notebook.',
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: PixelButton(
                            label: 'Sign In',
                            variant: !_isSignUp
                                ? PixelButtonVariant.secondary
                                : PixelButtonVariant.paper,
                            expanded: true,
                            onPressed: () => setState(() {
                              _isSignUp = false;
                              _errorMessage = null;
                            }),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: PixelButton(
                            label: 'Sign Up',
                            variant: _isSignUp
                                ? PixelButtonVariant.strawberry
                                : PixelButtonVariant.paper,
                            expanded: true,
                            onPressed: () => setState(() {
                              _isSignUp = true;
                              _errorMessage = null;
                            }),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    PixelFrameCard(
                      backgroundColor: palette.surfaceMist,
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            TextFormField(
                              controller: _emailController,
                              keyboardType: TextInputType.emailAddress,
                              textInputAction: TextInputAction.next,
                              decoration: const InputDecoration(
                                labelText: 'Email',
                                hintText: 'you@example.com',
                              ),
                              validator: (value) {
                                final text = value?.trim() ?? '';
                                if (text.isEmpty || !text.contains('@')) {
                                  return 'Please enter a valid email address.';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 14),
                            TextFormField(
                              controller: _passwordController,
                              obscureText: true,
                              textInputAction: TextInputAction.done,
                              onFieldSubmitted: (_) => _submit(),
                              decoration: const InputDecoration(
                                labelText: 'Password',
                                hintText: 'At least 6 characters',
                              ),
                              validator: (value) {
                                if ((value ?? '').length < 6) {
                                  return 'Password must be at least 6 characters.';
                                }
                                return null;
                              },
                            ),
                            if (_errorMessage != null) ...[
                              const SizedBox(height: 14),
                              PixelFrameCard(
                                backgroundColor: palette.accentStrawberry,
                                shadowOffset: const Offset(2, 2),
                                padding: const EdgeInsets.all(10),
                                child: Text(
                                  _errorMessage!,
                                  style: textTheme.bodySmall,
                                ),
                              ),
                            ],
                            const SizedBox(height: 18),
                            PixelButton(
                              label: _isSubmitting
                                  ? 'Please wait...'
                                  : (_isSignUp
                                        ? 'Create Notebook'
                                        : 'Open Notebook'),
                              icon: _isSignUp
                                  ? Icons.auto_awesome
                                  : Icons.menu_book_rounded,
                              variant: PixelButtonVariant.primary,
                              expanded: true,
                              onPressed: _isSubmitting ? null : _submit,
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (!isSupabaseReady) ...[
                      const SizedBox(height: 18),
                      PixelFrameCard(
                        backgroundColor: palette.cardMatcha,
                        washiTapeColor: palette.accentStrawberry,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              'Offline Preview Mode',
                              style: textTheme.titleMedium,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Supabase keys are not configured yet (see supabase/README.md). You can still explore onboarding and the planner shell locally!',
                              style: textTheme.bodySmall,
                            ),
                            const SizedBox(height: 12),
                            PixelButton(
                              label: 'Preview Without Account',
                              icon: Icons.play_arrow_rounded,
                              variant: PixelButtonVariant.secondary,
                              expanded: true,
                              onPressed: _isSubmitting
                                  ? null
                                  : () => ref
                                        .read(
                                          sessionControllerProvider.notifier,
                                        )
                                        .enterPreviewMode(),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
