// ignore_for_file: use_build_context_synchronously
import 'package:chatapp_flutter/features/common/widgets/snackbar_helper.dart';
import 'package:chatapp_flutter/features/auth/services/auth_service.dart';
import 'package:chatapp_flutter/features/auth/services/auth_method.dart';
import 'package:chatapp_flutter/features/auth/services/facebook_auth_service.dart';
import 'package:chatapp_flutter/features/auth/providers/auth_form_provider.dart';
import 'package:chatapp_flutter/routing/routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:chatapp_flutter/features/auth/ui/widgets/account_linking_dialog.dart';

class UserLoginScreen extends ConsumerStatefulWidget {
  const UserLoginScreen({super.key});

  @override
  ConsumerState<UserLoginScreen> createState() => _UserLoginScreenState();
}

class _UserLoginScreenState extends ConsumerState<UserLoginScreen> {
  bool _isGoogleLoading = false;
  bool _isFacebookLoading = false;

  Future<void> _signInWithGoogle() async {
    setState(() {
      _isGoogleLoading = true;
    });
    try {
      final userCredential = await GoogleSignInService.signInWithGoogle();
      if (!mounted) return;
      if (userCredential != null) {
        if (!mounted) return;
        context.go(Routes.main);
      }
    } catch (e) {
      if (!mounted) return;
      showAppSnackbar(
        context: context,
        type: SnackbarType.error,
        description: "Google Login Failed",
      );
    } finally {
      if (mounted) {
        setState(() {
          _isGoogleLoading = false;
        });
      }
    }
  }

  Future<void> _signInWithFacebook() async {
    setState(() {
      _isFacebookLoading = true;
    });
    try {
      final userCredential = await FacebookSignInService.signInWithFacebook();
      if (!mounted) return;
      if (userCredential != null) {
        context.go(Routes.main);
      }
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      if (e.code == 'account-exists-with-different-credential') {
        await _handleAccountLinking(e);
        return;
      }
      showAppSnackbar(
        context: context,
        type: SnackbarType.error,
        description: "Facebook Login Failed: ${e.message}",
      );
    } catch (e) {
      if (!mounted) return;
      showAppSnackbar(
        context: context,
        type: SnackbarType.error,
        description: "Facebook Login Failed",
      );
    } finally {
      if (mounted) {
        setState(() {
          _isFacebookLoading = false;
        });
      }
    }
  }

  Future<void> _handleAccountLinking(FirebaseAuthException error) async {
    final email = error.email;
    final pendingCredential = error.credential;

    if (email == null || pendingCredential == null) {
      if (!mounted) return;
      showAppSnackbar(
        context: context,
        type: SnackbarType.error,
        description: "Unable to link accounts. Please try again.",
      );
      return;
    }

    final bool? shouldLink = await showDialog<bool>(
      context: context,
      builder: (context) => AccountLinkingDialog(
        email: email,
        existingProvider: 'Google',
        onLinkAccount: () => Navigator.of(context).pop(true),
        onCancel: () => Navigator.of(context).pop(false),
      ),
    );

    if (shouldLink != true || !mounted) return;

    try {
      setState(() {
        _isFacebookLoading = true;
      });

      // Sign in with Google to get credential
      final googleCredential =
          await GoogleSignInService.signInWithGoogleForLinking();

      if (googleCredential == null) {
        if (!mounted) return;
        showAppSnackbar(
          context: context,
          type: SnackbarType.error,
          description: "Google sign-in cancelled",
        );
        return;
      }

      // Sign in with the existing provider (Google)
      final userCredential = await FirebaseAuth.instance.signInWithCredential(
        googleCredential,
      );

      // Link the pending Facebook credential
      if (userCredential.user != null) {
        await FacebookSignInService.linkFacebookCredential(pendingCredential);

        if (!mounted) return;
        showAppSnackbar(
          context: context,
          type: SnackbarType.success,
          description: "Accounts linked successfully!",
        );
        context.go(Routes.main);
      }
    } catch (e) {
      if (!mounted) return;
      showAppSnackbar(
        context: context,
        type: SnackbarType.error,
        description: "Failed to link accounts",
      );
    } finally {
      if (mounted) {
        setState(() {
          _isFacebookLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final formState = ref.watch(authFormProvider);
    final formNotifer = ref.read(authFormProvider.notifier);
    final authMethod = ref.read(authServiceProvider);
    void login() async {
      formNotifer.setLoading(true);
      final res = await authMethod.loginUser(
        email: formState.email,
        password: formState.password,
      );
      formNotifer.setLoading(false);
      if (res == "success") {
        context.go(Routes.main);
        showAppSnackbar(
          context: context,
          type: SnackbarType.success,
          description: "Successful Login",
        );
      } else {
        showAppSnackbar(
          context: context,
          type: SnackbarType.error,
          description: res,
        );
      }
    }

    return Scaffold(
      body: Stack(
        children: [
          // Background - 2 phần: trắng trên, xanh dưới
          Column(
            children: [
              // Phần trắng trên (40%)
              Expanded(flex: 40, child: Container(color: Colors.white)),
              // Phần xanh dưới (60%) với viền trên bo cong
              Expanded(
                flex: 60,
                child: Container(
                  decoration: const BoxDecoration(
                    color: Color(0xFF01a985),
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(40),
                      topRight: Radius.circular(40),
                    ),
                  ),
                ),
              ),
            ],
          ),

          // Content với container nổi ở giữa
          SafeArea(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  const SizedBox(height: 40),

                  // Logo
                  const Text(
                    'YONTALK',
                    style: TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF01a985),
                      letterSpacing: 4,
                    ),
                  ),

                  const SizedBox(height: 40),

                  // Container card nổi ở giữa
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Container(
                      padding: const EdgeInsets.all(28),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: const Color(0xFF01a985),
                          width: 2.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 20,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          // Header
                          const Text(
                            'SignIn',
                            style: TextStyle(
                              fontSize: 30,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF01a985),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Talk Together, Stay Connected',
                            style: TextStyle(
                              fontSize: 15,
                              color: Colors.grey.shade600,
                            ),
                          ),

                          const SizedBox(height: 28),

                          // Email field
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Padding(
                                padding: EdgeInsets.only(left: 4, bottom: 8),
                                child: Text(
                                  'Email',
                                  style: TextStyle(
                                    fontSize: 15,
                                    color: Color(0xFF01a985),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              TextField(
                                autocorrect: false,
                                onChanged: (value) =>
                                    formNotifer.updateEmail(value),
                                keyboardType: TextInputType.emailAddress,
                                decoration: InputDecoration(
                                  hintText: 'Jhon@gmail.com',
                                  hintStyle: TextStyle(
                                    color: Colors.grey.shade500,
                                    fontSize: 15,
                                  ),
                                  filled: true,
                                  fillColor: const Color(0xFFD9EAD3),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    borderSide: BorderSide.none,
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    borderSide: BorderSide.none,
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    borderSide: const BorderSide(
                                      color: Color(0xFF01a985),
                                      width: 1.5,
                                    ),
                                  ),
                                  errorBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    borderSide: const BorderSide(
                                      color: Colors.red,
                                      width: 1.5,
                                    ),
                                  ),
                                  focusedErrorBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    borderSide: const BorderSide(
                                      color: Colors.red,
                                      width: 1.5,
                                    ),
                                  ),
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 16,
                                  ),
                                  errorText: formState.emailError,
                                  errorStyle: const TextStyle(fontSize: 11),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 18),

                          // Password field
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Padding(
                                padding: EdgeInsets.only(left: 4, bottom: 8),
                                child: Text(
                                  'Password',
                                  style: TextStyle(
                                    fontSize: 15,
                                    color: Color(0xFF01a985),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              TextField(
                                autocorrect: false,
                                onChanged: (value) =>
                                    formNotifer.updatePassword(value),
                                keyboardType: TextInputType.visiblePassword,
                                obscureText: formState.isPasswordHidden,
                                decoration: InputDecoration(
                                  hintText: '••••••••',
                                  hintStyle: TextStyle(
                                    color: Colors.grey.shade500,
                                    fontSize: 15,
                                  ),
                                  filled: true,
                                  fillColor: const Color(0xFFD9EAD3),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    borderSide: BorderSide.none,
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    borderSide: BorderSide.none,
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    borderSide: const BorderSide(
                                      color: Color(0xFF01a985),
                                      width: 1.5,
                                    ),
                                  ),
                                  errorBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    borderSide: const BorderSide(
                                      color: Colors.red,
                                      width: 1.5,
                                    ),
                                  ),
                                  focusedErrorBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    borderSide: const BorderSide(
                                      color: Colors.red,
                                      width: 1.5,
                                    ),
                                  ),
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 16,
                                  ),
                                  errorText: formState.passwordError,
                                  errorStyle: const TextStyle(fontSize: 11),
                                  suffixIcon: IconButton(
                                    onPressed: () =>
                                        formNotifer.togglePasswordVisibility(),
                                    icon: Icon(
                                      formState.isPasswordHidden
                                          ? Icons.visibility_off
                                          : Icons.visibility,
                                      color: const Color(0xFF01a985),
                                      size: 20,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 14),

                          // Create new Account / SignUp
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'Create new Account? ',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                              GestureDetector(
                                onTap: () {
                                  context.push(Routes.signup);
                                },
                                child: const Text(
                                  'SignUp',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Color(0xFF01a985),
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 22),

                          // Social login buttons
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              // Facebook button
                              GestureDetector(
                                onTap: _isFacebookLoading
                                    ? null
                                    : _signInWithFacebook,
                                child: Container(
                                  width: 54,
                                  height: 54,
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    border: Border.all(
                                      color: const Color(0xFF01a985),
                                      width: 2,
                                    ),
                                    borderRadius: BorderRadius.circular(12),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.08),
                                        blurRadius: 8,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: _isFacebookLoading
                                      ? const Center(
                                          child: SizedBox(
                                            width: 22,
                                            height: 22,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2.5,
                                              valueColor:
                                                  AlwaysStoppedAnimation<Color>(
                                                    Color(0xFF01a985),
                                                  ),
                                            ),
                                          ),
                                        )
                                      : Transform.translate(
                                          offset: const Offset(0, 12),
                                          child: SvgPicture.asset(
                                            'assets/images/facebook.svg',
                                            width: 50,
                                            height: 50,
                                          ),
                                        ),
                                ),
                              ),

                              const SizedBox(width: 18),

                              // Google button
                              GestureDetector(
                                onTap: _isGoogleLoading
                                    ? null
                                    : _signInWithGoogle,
                                child: Container(
                                  width: 54,
                                  height: 54,
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    border: Border.all(
                                      color: const Color(0xFF01a985),
                                      width: 2,
                                    ),
                                    borderRadius: BorderRadius.circular(12),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.08),
                                        blurRadius: 8,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: _isGoogleLoading
                                      ? const Center(
                                          child: SizedBox(
                                            width: 22,
                                            height: 22,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2.5,
                                              valueColor:
                                                  AlwaysStoppedAnimation<Color>(
                                                    Color(0xFF01a985),
                                                  ),
                                            ),
                                          ),
                                        )
                                      : Center(
                                          child: Transform.translate(
                                            offset: const Offset(0, 2),
                                            child: SvgPicture.asset(
                                              'assets/images/google.svg',
                                              width: 26,
                                              height: 26,
                                            ),
                                          ),
                                        ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 18),

                          // Forgot Password
                          GestureDetector(
                            onTap: () {
                              // TODO: Implement forgot password
                            },
                            child: const Text(
                              'Forgot Password?',
                              style: TextStyle(
                                fontSize: 14,
                                color: Color(0xFF01a985),
                              ),
                            ),
                          ),

                          const SizedBox(height: 24),

                          // Login Button
                          formState.isLoading
                              ? const Center(
                                  child: CircularProgressIndicator(
                                    color: Color(0xFF01a985),
                                  ),
                                )
                              : SizedBox(
                                  width: double.infinity,
                                  height: 52,
                                  child: ElevatedButton(
                                    onPressed: formState.isFormValid
                                        ? login
                                        : null,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFF007F3D),
                                      disabledBackgroundColor:
                                          Colors.grey.shade400,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      elevation: 0,
                                      shadowColor: Colors.black.withOpacity(
                                        0.2,
                                      ),
                                    ),
                                    child: const Text(
                                      'Login',
                                      style: TextStyle(
                                        fontSize: 19,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                        letterSpacing: 0.5,
                                      ),
                                    ),
                                  ),
                                ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
