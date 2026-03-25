import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:engineering_platform/core/constants/colors.dart';
import 'package:engineering_platform/core/constants/translations.dart';
import 'package:engineering_platform/core/state/language_state.dart';
import 'package:engineering_platform/core/constants/assets.dart';
import 'package:engineering_platform/core/state/user_state.dart';
import 'package:engineering_platform/core/services/supabase_service.dart';
import 'package:engineering_platform/core/state/theme_state.dart';
import 'package:engineering_platform/core/utils/validation_utils.dart';
import 'package:engineering_platform/core/data/auth_data.dart';
import 'package:engineering_platform/presentation/web/auth/widgets/auth_widgets.dart';
import 'package:engineering_platform/data/repositories/auth_repository_impl.dart';
final authRepository = AuthRepositoryImpl(SupabaseService());

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  bool _isPasswordVisible = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    try {
      final response = await authRepository.signIn(
        email: _emailController.text,
        password: _passwordController.text,
      );

      if (response.user != null) {
        final userData = await supabaseService.client
            .from('users')
            .select('role')
            .eq('id', response.user!.id)
            .single();

        final role = userData['role'] as String?;
        await userState.updateFromSupabase(response.user!);

        if (role != null && mounted) {
          switch (role) {
            case 'client':
              Navigator.pushNamedAndRemoveUntil(context, '/client/home', (_) => false);
              break;
            case 'admin':
              Navigator.pushNamedAndRemoveUntil(context, '/admin', (_) => false);
              break;
            case 'engineer':
              Navigator.pushNamedAndRemoveUntil(context, '/engineer/dashboard', (_) => false);
              break;
            case 'technician':
              Navigator.pushNamedAndRemoveUntil(context, '/technician/dashboard', (_) => false);
              break;
            default:
              Navigator.pushNamedAndRemoveUntil(context, '/login', (_) => false);
          }
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString()), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 900;

    return ValueListenableBuilder<String>(
      valueListenable: languageNotifier,
      builder: (context, lang, child) {
        return ValueListenableBuilder<ThemeMode>(
          valueListenable: authThemeNotifier,
          builder: (context, themeMode, _) {
            final isDark = themeMode == ThemeMode.dark;
            final textColor = isDark ? Colors.white : AppColors.textPrimary;
            final subTextColor = isDark ? Colors.white60 : AppColors.textSecondary;

            return Scaffold(
              body: Container(
                width: double.infinity,
                height: double.infinity,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft, end: Alignment.bottomRight,
                    colors: isDark
                        ? [const Color(0xFF0F172A), const Color(0xFF1E293B), const Color(0xFF334155)]
                        : [AppColors.primary, const Color(0xFFA855F7), const Color(0xFFEC4899)],
                  ),
                ),
                child: Stack(
                  children: [
                    Center(
                      child: SingleChildScrollView(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Container(
                            constraints: BoxConstraints(maxWidth: isMobile ? 500 : 1000),
                            clipBehavior: Clip.antiAlias,
                            decoration: BoxDecoration(
                              color: isDark ? const Color(0xFF1E293B) : Colors.white,
                              borderRadius: BorderRadius.circular(24),
                              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.1), blurRadius: 30, offset: const Offset(0, 15))],
                            ),
                            child: Flex(
                              direction: isMobile ? Axis.vertical : Axis.horizontal,
                              children: [
                                // ── Left - Branding ──
                                Flexible(
                                  flex: isMobile ? 0 : 1,
                                  child: Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 60),
                                    decoration: BoxDecoration(color: isDark ? const Color(0xFF0F172A) : AppColors.accent),
                                    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                                      Text(AppTranslations.get('login_title', lang), textAlign: TextAlign.center,
                                        style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: Colors.white)),
                                      const SizedBox(height: 12),
                                      Text(AppTranslations.get('login_subtitle', lang), textAlign: TextAlign.center,
                                        style: TextStyle(fontSize: 16, color: Colors.white.withValues(alpha: 0.8))),
                                      const SizedBox(height: 40),
                                      ValueListenableBuilder(
                                        valueListenable: userState.profileImageBytes,
                                        builder: (context, imageBytes, _) {
                                          return Container(
                                            width: 220, height: 220,
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              border: Border.all(color: Colors.white.withValues(alpha: 0.2), width: 10),
                                              image: DecorationImage(
                                                image: imageBytes != null ? MemoryImage(imageBytes) : const AssetImage(AppAssets.logo) as ImageProvider,
                                                fit: BoxFit.cover,
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                    ]),
                                  ),
                                ),
                                // ── Right - Form ──
                                Flexible(
                                  flex: isMobile ? 0 : 1,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 60),
                                    child: Form(
                                      key: _formKey,
                                      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                                        Text(AppTranslations.get('login_btn', lang),
                                          style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: textColor)),
                                        const SizedBox(height: 40),

                                        // Email
                                        TextFormField(
                                          controller: _emailController,
                                          style: TextStyle(color: textColor),
                                          validator: (v) => ValidationUtils.validateEmail(v, lang),
                                          decoration: _inputDecoration(AppTranslations.get('email', lang),
                                            Icons.email_outlined, isDark, hint: AppTranslations.get('email_hint', lang)),
                                        ),
                                        const SizedBox(height: 30),

                                        // Password
                                        TextFormField(
                                          controller: _passwordController,
                                          obscureText: !_isPasswordVisible,
                                          style: TextStyle(color: textColor),
                                          validator: (v) => ValidationUtils.validatePassword(v, lang),
                                          decoration: _inputDecoration(AppTranslations.get('password', lang),
                                            Icons.lock_outline, isDark, hint: AppTranslations.get('password_hint', lang),
                                            suffix: IconButton(
                                              icon: Icon(_isPasswordVisible ? Icons.visibility_off : Icons.visibility,
                                                color: isDark ? Colors.white70 : Colors.grey),
                                              onPressed: () => setState(() => _isPasswordVisible = !_isPasswordVisible),
                                            )),
                                        ),
                                        const SizedBox(height: 15),

                                        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                                          Row(children: [
                                            Checkbox(value: true, onChanged: (v) {}, activeColor: AppColors.accent,
                                              side: isDark ? const BorderSide(color: Colors.white24) : null),
                                            Text(AppTranslations.get('remember_me', lang),
                                              style: TextStyle(fontSize: 14, color: textColor)),
                                          ]),
                                          TextButton(
                                            onPressed: () => Navigator.pushNamed(context, '/forget-password'),
                                            child: Text(AppTranslations.get('forgot_password', lang),
                                              style: const TextStyle(color: AppColors.accent, fontSize: 14)),
                                          ),
                                        ]),
                                        const SizedBox(height: 30),

                                        // Login Button
                                        SizedBox(width: double.infinity, height: 50,
                                          child: ElevatedButton(
                                            onPressed: _isLoading ? null : _login,
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: isDark ? Colors.blue.shade700 : AppColors.primaryDark,
                                              foregroundColor: Colors.white, elevation: 0,
                                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                            ),
                                            child: _isLoading
                                                ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                                                : Text(AppTranslations.get('login_btn', lang),
                                                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                                          ),
                                        ),
                                        const SizedBox(height: 30),

                                        Text(AppTranslations.get('continue_with', lang),
                                          style: TextStyle(color: subTextColor, fontSize: 14)),
                                        const SizedBox(height: 20),

                                        Row(
                                          children: AuthData.socialButtons.map((btn) => Expanded(
                                            child: Padding(
                                              padding: const EdgeInsets.symmetric(horizontal: 8),
                                              child: SocialButton(icon: btn['icon'], label: btn['label'], onPressed: () {}, isDark: isDark),
                                            ),
                                          )).toList(),
                                        ),
                                        const SizedBox(height: 30),

                                        Wrap(alignment: WrapAlignment.center, crossAxisAlignment: WrapCrossAlignment.center, children: [
                                          Text(AppTranslations.get('no_account', lang), style: TextStyle(color: subTextColor)),
                                          TextButton(
                                            onPressed: () => Navigator.pushNamed(context, '/signup'),
                                            child: Text(AppTranslations.get('signup_btn', lang),
                                              style: const TextStyle(color: AppColors.accent, fontWeight: FontWeight.bold)),
                                          ),
                                        ]),
                                        const SizedBox(height: 10),
                                        TextButton(
                                          onPressed: () => Navigator.pushNamed(context, '/'),
                                          child: Text(AppTranslations.get('back_to_home', lang),
                                            style: TextStyle(color: subTextColor)),
                                        ),
                                      ]),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    Positioned(top: 20, left: 20, child: AuthThemeToggle(isDark: isDark)),
                    Positioned(
                      top: 20, right: 20,
                      child: Row(children: [
                        LangToggle(label: 'EN', code: 'en', isActive: lang == 'en'),
                        const SizedBox(width: 8),
                        LangToggle(label: 'AR', code: 'ar', isActive: lang == 'ar'),
                      ]),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  InputDecoration _inputDecoration(String label, IconData icon, bool isDark, {String? hint, Widget? suffix}) {
    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(color: isDark ? Colors.white70 : null),
      prefixIcon: Icon(icon, color: AppColors.accent),
      hintText: hint,
      hintStyle: TextStyle(color: isDark ? Colors.white30 : Colors.grey.shade400),
      suffixIcon: suffix,
      enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: isDark ? Colors.white10 : Colors.grey.shade300)),
      focusedBorder: const UnderlineInputBorder(borderSide: BorderSide(color: AppColors.accent, width: 2)),
    );
  }
}
