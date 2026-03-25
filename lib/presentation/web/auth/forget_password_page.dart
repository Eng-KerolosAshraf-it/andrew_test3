import 'package:flutter/material.dart';
import 'package:engineering_platform/core/services/supabase_service.dart';
import 'package:engineering_platform/core/constants/colors.dart';
import 'package:engineering_platform/core/constants/translations.dart';
import 'package:engineering_platform/core/state/language_state.dart';
import 'package:engineering_platform/presentation/web/auth/widgets/auth_widgets.dart';

class ForgetPasswordPage extends StatefulWidget {
  const ForgetPasswordPage({super.key});

  @override
  State<ForgetPasswordPage> createState() => _ForgetPasswordPageState();
}

class _ForgetPasswordPageState extends State<ForgetPasswordPage> {
  final _emailController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _sendResetLink() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    try {
      await supabaseService.client.auth.resetPasswordForEmail(
        _emailController.text.trim(),
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Password reset link sent!'), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to send reset link: $e'),
            backgroundColor: Colors.redAccent, behavior: SnackBarBehavior.floating),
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
        return Scaffold(
          body: Container(
            width: double.infinity,
            height: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft, end: Alignment.bottomRight,
                colors: [Color(0xFF6366F1), Color(0xFFA855F7), Color(0xFFEC4899)],
              ),
            ),
            child: Stack(
              children: [
                Center(
                  child: SingleChildScrollView(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Container(
                        constraints: BoxConstraints(maxWidth: isMobile ? 500 : 600),
                        clipBehavior: Clip.antiAlias,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 30, offset: const Offset(0, 15))],
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 60),
                        child: Form(
                          key: _formKey,
                          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                            Text(AppTranslations.get('Forget Password', lang),
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                            const SizedBox(height: 40),

                            TextFormField(
                              controller: _emailController,
                              validator: (v) {
                                if (v == null || v.isEmpty) return AppTranslations.get('required_field', lang);
                                if (!v.contains('@')) return AppTranslations.get('invalid_email', lang);
                                return null;
                              },
                              decoration: InputDecoration(
                                labelText: AppTranslations.get('email', lang),
                                prefixIcon: const Icon(Icons.email_outlined, color: Color(0xFF7C3AED)),
                                enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.grey.shade300)),
                                focusedBorder: const UnderlineInputBorder(borderSide: BorderSide(color: Color(0xFF7C3AED), width: 2)),
                              ),
                            ),
                            const SizedBox(height: 30),

                            SizedBox(
                              width: double.infinity, height: 50,
                              child: ElevatedButton(
                                onPressed: _isLoading ? null : _sendResetLink,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF5046E5), foregroundColor: Colors.white,
                                  elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                ),
                                child: Text(
                                  _isLoading ? AppTranslations.get('sending', lang) : AppTranslations.get('Send Reset Link', lang),
                                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                ),
                              ),
                            ),
                            const SizedBox(height: 30),

                            TextButton(
                              onPressed: () => Navigator.pushNamed(context, '/login'),
                              child: Text(AppTranslations.get('Back To Login', lang),
                                style: TextStyle(color: Colors.grey.shade600)),
                            ),
                          ]),
                        ),
                      ),
                    ),
                  ),
                ),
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
  }
}
