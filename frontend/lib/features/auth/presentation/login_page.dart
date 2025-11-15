import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../application/auth_controller.dart';
import '../application/auth_state.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    await ref
        .read(authControllerProvider.notifier)
        .login(
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final authState = ref.watch(authControllerProvider);
    final clientId = ref.watch(currentClientIdProvider);
    final palette = _paletteFor(theme, clientId);

    ref.listen<AuthState>(authControllerProvider, (previous, next) {
      if (!next.isLoading && next.errorMessage != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          final messenger = ScaffoldMessenger.of(context);
          messenger
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(next.errorMessage!)));
        });
      }
    });

    return Scaffold(
      backgroundColor: palette.backgroundColor,
      body: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: ClipPath(
              clipper: _TopWaveClipper(),
              child: Container(
                height: 260,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: palette.topGradient,
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    stops: List.generate(
                      palette.topGradient.length,
                      (index) => index / (palette.topGradient.length - 1),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: ClipPath(
              clipper: _BottomWaveClipper(),
              child: Container(
                height: 240,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: palette.bottomGradient,
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    stops: List.generate(
                      palette.bottomGradient.length,
                      (index) => index / (palette.bottomGradient.length - 1),
                    ),
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 32,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Login',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: palette.titleColor,
                        letterSpacing: 0.4,
                      ),
                    ),
                    const SizedBox(height: 28),
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            color: palette.cardColor,
                            borderRadius: BorderRadius.circular(36),
                            boxShadow: [
                              BoxShadow(
                                color: palette.shadowColor,
                                blurRadius: 30,
                                offset: const Offset(0, 18),
                                spreadRadius: -16,
                              ),
                            ],
                          ),
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(28, 36, 28, 56),
                            child: Form(
                              key: _formKey,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  if (authState.errorMessage != null) ...[
                                    Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: theme.colorScheme.errorContainer
                                            .withValues(alpha: 0.35),
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      child: Text(
                                        authState.errorMessage!,
                                        style: theme.textTheme.bodyMedium
                                            ?.copyWith(
                                              color: theme.colorScheme.error,
                                            ),
                                      ),
                                    ),
                                    const SizedBox(height: 20),
                                  ],
                                  TextFormField(
                                    controller: _emailController,
                                    cursorColor: palette.accentColor,
                                    style: TextStyle(color: palette.bodyColor),
                                    decoration: InputDecoration(
                                      filled: true,
                                      fillColor: palette.inputFillColor,
                                      labelText: 'E-mail',
                                      labelStyle: TextStyle(
                                        color: palette.subtleColor,
                                        fontWeight: FontWeight.w500,
                                      ),
                                      prefixIcon: Icon(
                                        Icons.email_outlined,
                                        color: palette.subtleColor,
                                      ),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(28),
                                        borderSide: BorderSide.none,
                                      ),
                                    ),
                                    keyboardType: TextInputType.emailAddress,
                                    textInputAction: TextInputAction.next,
                                    validator: (value) {
                                      if (value == null || value.isEmpty) {
                                        return 'Informe seu e-mail';
                                      }
                                      if (!value.contains('@')) {
                                        return 'E-mail inválido';
                                      }
                                      return null;
                                    },
                                  ),
                                  const SizedBox(height: 18),
                                  TextFormField(
                                    controller: _passwordController,
                                    cursorColor: palette.accentColor,
                                    style: TextStyle(color: palette.bodyColor),
                                    decoration: InputDecoration(
                                      filled: true,
                                      fillColor: palette.inputFillColor,
                                      labelText: 'Senha',
                                      labelStyle: TextStyle(
                                        color: palette.subtleColor,
                                        fontWeight: FontWeight.w500,
                                      ),
                                      prefixIcon: Icon(
                                        Icons.lock_outline,
                                        color: palette.subtleColor,
                                      ),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(28),
                                        borderSide: BorderSide.none,
                                      ),
                                    ),
                                    obscureText: true,
                                    textInputAction: TextInputAction.done,
                                    onFieldSubmitted: (_) => _submit(),
                                    validator: (value) {
                                      if (value == null || value.isEmpty) {
                                        return 'Informe sua senha';
                                      }
                                      if (value.length < 6) {
                                        return 'Senha precisa ter ao menos 6 caracteres';
                                      }
                                      return null;
                                    },
                                  ),
                                  const SizedBox(height: 14),
                                ],
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          right: 28,
                          bottom: -32,
                          child: _LoginSubmitButton(
                            onPressed: authState.isLoading ? null : _submit,
                            isLoading: authState.isLoading,
                            color: palette.accentColor,
                            iconColor: palette.buttonIconColor,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 96),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  _LoginPalette _paletteFor(ThemeData theme, String clientId) {
    switch (clientId) {
      case 'brazil-store':
        return const _LoginPalette(
          topGradient: [
            Color(0xFF0F9D58),
            Color(0xFF2E7D32),
            Color(0xFF43A047),
            Color(0xFF66BB6A),
          ],
          bottomGradient: [
            Color(0xFF7C3AED),
            Color(0xFF6D28D9),
            Color(0xFF5B21B6),
            Color(0xFF4C1D95),
          ],
          backgroundColor: Color(0xFFF1F8E9),
          cardColor: Colors.white,
          titleColor: Color(0xFF1B5E20),
          bodyColor: Color(0xFF2E7D32),
          subtleColor: Color(0x802E7D32),
          accentColor: Color(0xFF43A047),
          inputFillColor: Color(0xFFE8F5E9),
          shadowColor: Color(0x332E7D32),
          registerGradient: [
            Color(0xFF66BB6A),
            Color(0xFF43A047),
            Color(0xFF34A853),
          ],
          buttonIconColor: Colors.white,
        );
      case 'europe-store':
        return const _LoginPalette(
          topGradient: [
            Color(0xFF7C3AED),
            Color(0xFF8B5CF6),
            Color(0xFF6D28D9),
            Color(0xFF5B21B6),
          ],
          bottomGradient: [
            Color(0xFF8B5CF6),
            Color(0xFF7C3AED),
            Color(0xFF6D28D9),
            Color(0xFF5B21B6),
          ],
          backgroundColor: Color(0xFF0F172A),
          cardColor: Color(0xFF141A2F),
          titleColor: Colors.white,
          bodyColor: Color(0xFFE5E7EB),
          subtleColor: Color(0x80D1D5DB),
          accentColor: Color(0xFF8B5CF6),
          inputFillColor: Color(0xFF1E2542),
          shadowColor: Color(0x990B1120),
          registerGradient: [
            Color(0xFF8B5CF6),
            Color(0xFF7C3AED),
            Color(0xFF6D28D9),
          ],
          buttonIconColor: Colors.white,
        );
      default:
        final colorScheme = theme.colorScheme;
        return _LoginPalette(
          topGradient: [
            colorScheme.primary.withValues(alpha: 0.9),
            colorScheme.secondary.withValues(alpha: 0.9),
          ],
          bottomGradient: [
            colorScheme.secondary.withValues(alpha: 0.8),
            colorScheme.primary.withValues(alpha: 0.7),
          ],
          backgroundColor: theme.scaffoldBackgroundColor,
          cardColor: colorScheme.surface,
          titleColor: colorScheme.onSurface,
          bodyColor: colorScheme.onSurface.withValues(alpha: 0.85),
          subtleColor: colorScheme.onSurface.withValues(alpha: 0.6),
          accentColor: colorScheme.primary,
          inputFillColor: colorScheme.surface.withValues(alpha: 0.95),
          shadowColor: colorScheme.shadow,
          registerGradient: [colorScheme.primary, colorScheme.secondary],
          buttonIconColor: colorScheme.onPrimary,
        );
    }
  }
}

class _LoginPalette {
  const _LoginPalette({
    required this.topGradient,
    required this.bottomGradient,
    required this.backgroundColor,
    required this.cardColor,
    required this.titleColor,
    required this.bodyColor,
    required this.subtleColor,
    required this.accentColor,
    required this.inputFillColor,
    required this.shadowColor,
    required this.registerGradient,
    required this.buttonIconColor,
  });

  final List<Color> topGradient;
  final List<Color> bottomGradient;
  final Color backgroundColor;
  final Color cardColor;
  final Color titleColor;
  final Color bodyColor;
  final Color subtleColor;
  final Color accentColor;
  final Color inputFillColor;
  final Color shadowColor;
  final List<Color> registerGradient;
  final Color buttonIconColor;
}

class _LoginSubmitButton extends StatelessWidget {
  const _LoginSubmitButton({
    required this.onPressed,
    required this.isLoading,
    required this.color,
    required this.iconColor,
  });

  final VoidCallback? onPressed;
  final bool isLoading;
  final Color color;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isLoading ? null : onPressed,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        height: 64,
        width: 64,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.4),
              blurRadius: 24,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: Center(
          child: isLoading
              ? SizedBox(
                  height: 22,
                  width: 22,
                  child: CircularProgressIndicator(
                    color: iconColor,
                    strokeWidth: 2.4,
                  ),
                )
              : Icon(Icons.arrow_forward_rounded, size: 28, color: iconColor),
        ),
      ),
    );
  }
}

class _TopWaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path()..lineTo(0, size.height - 80);
    path.quadraticBezierTo(
      size.width * 0.25,
      size.height - 140,
      size.width * 0.5,
      size.height - 90,
    );
    path.quadraticBezierTo(
      size.width * 0.75,
      size.height - 40,
      size.width,
      size.height - 120,
    );
    path.lineTo(size.width, 0);
    return path..close();
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

class _BottomWaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path()..moveTo(0, 60);
    path.quadraticBezierTo(size.width * 0.25, 0, size.width * 0.5, 40);
    path.quadraticBezierTo(size.width * 0.75, 90, size.width, 20);
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    return path..close();
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
