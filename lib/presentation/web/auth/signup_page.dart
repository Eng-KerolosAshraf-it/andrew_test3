import 'package:flutter/material.dart';
import 'dart:typed_data';
import 'package:image_picker/image_picker.dart';
import 'package:engineering_platform/core/constants/colors.dart';
import 'package:engineering_platform/core/constants/translations.dart';
import 'package:engineering_platform/core/state/language_state.dart';
import 'package:engineering_platform/core/constants/assets.dart';
import 'package:engineering_platform/core/state/user_state.dart';
import 'package:engineering_platform/core/state/theme_state.dart';
import 'package:engineering_platform/core/utils/validation_utils.dart';
import 'package:engineering_platform/core/data/auth_data.dart';
import 'package:engineering_platform/presentation/web/auth/widgets/auth_widgets.dart';
import 'package:engineering_platform/data/repositories/auth_repository_impl.dart';
import 'package:engineering_platform/core/services/supabase_service.dart';
final authRepository = AuthRepositoryImpl(SupabaseService());

class SignupPage extends StatefulWidget {
  const SignupPage({super.key});

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  Uint8List? _profileImage;
  final _picker = ImagePicker();
  bool _isLoading = false;
  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      final bytes = await image.readAsBytes();
      setState(() => _profileImage = bytes);
    }
  }

  Future<void> _signup() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    try {
      await authRepository.signUp(
        email: _emailController.text,
        password: _passwordController.text,
        fullName: _nameController.text,
      );

      await userState.setUser(
        name: _nameController.text,
        email: _emailController.text,
        password: _passwordController.text,
        imageBytes: _profileImage,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Registration successful! Please check your email for confirmation.'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pushReplacementNamed(context, '/login');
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
                              color: isDark ? const Color(0xFF1E293B) : AppColors.white,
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
                                      Text(AppTranslations.get('signup_title', lang), textAlign: TextAlign.center,
                                        style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: AppColors.white)),
                                      const SizedBox(height: 12),
                                      Text(AppTranslations.get('signup_subtitle', lang), textAlign: TextAlign.center,
                                        style: TextStyle(fontSize: 16, color: AppColors.white.withValues(alpha: 0.8))),
                                      const SizedBox(height: 40),
                                      Container(
                                        width: 200, height: 200,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          border: Border.all(color: AppColors.white.withValues(alpha: 0.2), width: 10),
                                          image: const DecorationImage(image: AssetImage(AppAssets.logo), fit: BoxFit.cover),
                                        ),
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
                                        Text(AppTranslations.get('signup_btn', lang),
                                          style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: textColor)),
                                        const SizedBox(height: 30),

                                        // Profile Image
                                        GestureDetector(
                                          onTap: _pickImage,
                                          child: Stack(children: [
                                            Container(
                                              width: 100, height: 100,
                                              decoration: BoxDecoration(
                                                color: isDark ? Colors.white10 : AppColors.lightGrey,
                                                shape: BoxShape.circle,
                                                border: Border.all(color: AppColors.accent, width: 2),
                                                image: _profileImage != null
                                                    ? DecorationImage(image: MemoryImage(_profileImage!), fit: BoxFit.cover)
                                                    : null,
                                              ),
                                              child: _profileImage == null
                                                  ? const Icon(Icons.camera_alt_outlined, size: 40, color: AppColors.accent)
                                                  : null,
                                            ),
                                            Positioned(bottom: 0, right: 0,
                                              child: Container(
                                                padding: const EdgeInsets.all(4),
                                                decoration: const BoxDecoration(color: AppColors.accent, shape: BoxShape.circle),
                                                child: const Icon(Icons.add, color: Colors.white, size: 18),
                                              )),
                                          ]),
                                        ),
                                        const SizedBox(height: 10),
                                        Text(AppTranslations.get('upload_profile_photo', lang),
                                          style: TextStyle(color: subTextColor, fontSize: 14)),
                                        const SizedBox(height: 30),

                                        // Name
                                        TextFormField(
                                          controller: _nameController,
                                          style: TextStyle(color: textColor),
                                          validator: (v) => ValidationUtils.validateRequired(v, lang),
                                          decoration: _inputDecoration(AppTranslations.get('full_name', lang), Icons.person_outline, isDark),
                                        ),
                                        const SizedBox(height: 20),

                                        // Email
                                        TextFormField(
                                          controller: _emailController,
                                          style: TextStyle(color: textColor),
                                          validator: (v) => ValidationUtils.validateEmail(v, lang),
                                          decoration: _inputDecoration(AppTranslations.get('email', lang), Icons.email_outlined, isDark),
                                        ),
                                        const SizedBox(height: 20),

                                        // Password
                                        TextFormField(
                                          controller: _passwordController,
                                          obscureText: !_isPasswordVisible,
                                          style: TextStyle(color: textColor),
                                          validator: (v) => ValidationUtils.validatePassword(v, lang),
                                          decoration: _inputDecoration(AppTranslations.get('password', lang), Icons.lock_outline, isDark,
                                            suffix: IconButton(
                                              icon: Icon(_isPasswordVisible ? Icons.visibility_off : Icons.visibility,
                                                color: isDark ? Colors.white70 : Colors.grey),
                                              onPressed: () => setState(() => _isPasswordVisible = !_isPasswordVisible),
                                            )),
                                        ),
                                        const SizedBox(height: 20),

                                        // Confirm Password
                                        TextFormField(
                                          controller: _confirmPasswordController,
                                          obscureText: !_isConfirmPasswordVisible,
                                          style: TextStyle(color: textColor),
                                          validator: (v) {
                                            if (v == null || v.isEmpty) return AppTranslations.get('required_field', lang);
                                            if (v != _passwordController.text) return AppTranslations.get('passwords_not_match', lang);
                                            return null;
                                          },
                                          decoration: _inputDecoration(AppTranslations.get('confirm_password', lang), Icons.lock_reset_outlined, isDark,
                                            suffix: IconButton(
                                              icon: Icon(_isConfirmPasswordVisible ? Icons.visibility_off : Icons.visibility,
                                                color: isDark ? Colors.white70 : Colors.grey),
                                              onPressed: () => setState(() => _isConfirmPasswordVisible = !_isConfirmPasswordVisible),
                                            )),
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

                                        // Signup Button
                                        SizedBox(width: double.infinity, height: 50,
                                          child: ElevatedButton(
                                            onPressed: _isLoading ? null : _signup,
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: isDark ? Colors.blue.shade700 : AppColors.primaryDark,
                                              foregroundColor: Colors.white, elevation: 0,
                                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                            ),
                                            child: _isLoading
                                                ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                                                : Text(AppTranslations.get('signup_btn', lang),
                                                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                                          ),
                                        ),
                                        const SizedBox(height: 30),

                                        Wrap(alignment: WrapAlignment.center, crossAxisAlignment: WrapCrossAlignment.center, children: [
                                          Text(AppTranslations.get('have_account', lang), style: TextStyle(color: subTextColor)),
                                          TextButton(
                                            onPressed: () => Navigator.pushNamed(context, '/login'),
                                            child: Text(AppTranslations.get('login_btn', lang),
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

  InputDecoration _inputDecoration(String label, IconData icon, bool isDark, {Widget? suffix}) {
    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(color: isDark ? Colors.white70 : null),
      prefixIcon: Icon(icon, color: AppColors.accent),
      suffixIcon: suffix,
      enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: isDark ? Colors.white10 : Colors.grey.shade300)),
      focusedBorder: const UnderlineInputBorder(borderSide: BorderSide(color: AppColors.accent, width: 2)),
    );
  }
}
