import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mse_02/Widget/Auth/auth_heading.dart';
import 'package:mse_02/Widget/Auth/auth_text_fields.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import '../../Api/WhatsAppSupport.dart';
import '../../Api/login.dart';
import '../../Widget/Auth/auth_password_fields.dart';
import '../../Widget/DashboardRoutes.dart';

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  final FocusNode _emailFocus = FocusNode();
  final FocusNode _passwordFocus = FocusNode();

  final _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _isLoading = false;
  bool _rememberMe = false;

  @override
  void initState() {
    super.initState();
    _loadSavedCredentials();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  void _loadSavedCredentials() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    bool remember = prefs.getBool('remember_me') ?? false;

    if (remember) {
      String? savedEmail = prefs.getString('email');
      String? savedPassword = prefs.getString('password');
      setState(() {
        _rememberMe = remember;
        _emailController.text = savedEmail ?? '';
        _passwordController.text = savedPassword ?? '';
      });
    }
  }

  clearText() {
    _emailController.clear();
    _passwordController.clear();
  }

  _onLoginPressed() async {
    if (_formKey.currentState?.validate() ?? false) {
      setState(() => _isLoading = true);

      final result = await AuthService().login(
        email: _emailController.text,
        password: _passwordController.text,
        context: context,
      );

      setState(() => _isLoading = false);

      if (result.success) {
        SharedPreferences prefs = await SharedPreferences.getInstance();
        if (_rememberMe) {
          await prefs.setBool('remember_me', true);
          await prefs.setString('email', _emailController.text);
          await prefs.setString('password', _passwordController.text);
          await prefs.containsKey('authToken');
          await prefs.getString('roleId') ?? '';
          await prefs.getString('locationId') ?? '';
          print('Role ID: ${result.roleId}');
        } else {
          await prefs.remove('remember_me');
          await prefs.remove('email');
          await prefs.remove('password');
          await prefs.remove('authToken');
          await prefs.remove('roleId');
          await prefs.remove('locationId');
        }

        final dashboardRoute = getDashboardRouteByRole(result.roleId ?? '');
        Navigator.pushNamedAndRemoveUntil(
            context, dashboardRoute, (route) => false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: Stack(
        children: [
          // const AnimatedBackground(),
          Image.asset(
            'assets/background/image4.jpg',
            fit: BoxFit.fill,
            width: double.infinity,
            height: double.infinity,
          ),
          SafeArea(
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.symmetric(horizontal: 5.w),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: MediaQuery.of(context).size.height -
                      MediaQuery.of(context).padding.top,
                ),
                child: IntrinsicHeight(
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(height: 3.h),

                        // Help button
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            InkWell(
                              onTap: () => Support().openWhatsAppGroup(context),
                              borderRadius: BorderRadius.circular(8),
                              child: Row(
                                children: [
                                  Image.asset(
                                    'assets/logo/whatsapp-logo.png',
                                    height: 4.h,
                                  ),
                                  SizedBox(width: 2.w),
                                  Text(
                                    'Help',
                                    style: TextStyle(
                                      color: const Color(0xffFFF719),
                                      fontSize: 16.sp,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        // Logo section
                        Center(
                          child: Padding(
                            padding: EdgeInsets.only(top: 12.h),
                            child: AuthHeading(
                              logo: 'assets/logo/mills.png',
                              logoSize: 60.w,
                            ),
                          ),
                        ),

                        SizedBox(height: 12.h),

                        // Email field
                        AuthTextField(
                          size: 16.sp,
                          icon: Icons.alternate_email,
                          keyboardType: TextInputType.emailAddress,
                          labelText: "Email",
                          obscureText: false,
                          controller: _emailController,
                          focusNode: _emailFocus,
                          textInputAction: TextInputAction.next,
                          onFieldSubmitted: (_) {
                            FocusScope.of(context).requestFocus(_passwordFocus);
                          },
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'Please enter your email.';
                            }
                            if (!value.contains('@')) {
                              return 'Please enter a valid email.';
                            }
                            return null;
                          },
                        ),

                        SizedBox(height: 2.h),

                        // Password field
                        AuthPassField(
                          size: 16.sp,
                          icon: Icons.password_outlined,
                          keyboardType: TextInputType.text,
                          labelText: "Password",
                          controller: _passwordController,
                          focusNode: _passwordFocus,
                          textInputAction: TextInputAction.done,
                          onFieldSubmitted: (_) => _onLoginPressed(),
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'Please enter your password.';
                            }
                            if (value.length < 6) {
                              return 'Enter at least 6 characters.';
                            }
                            return null;
                          },
                        ),

                        SizedBox(height: 2.h),

                        // Remember Me checkbox
                        Row(
                          children: [
                            Checkbox(
                              side: BorderSide(color: Colors.white),
                              value: _rememberMe,
                              onChanged: (value) {
                                setState(() {
                                  _rememberMe = value ?? false;
                                });
                              },
                            ),
                            Text(
                              "Remember Me",
                              style: TextStyle(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w500,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),

                        SizedBox(height: 2.h),

                        // Login button
                        Hero(
                          tag: "Auth",
                          child: SizedBox(
                            width: double.infinity,
                            height: 6.h,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xff213448),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(2.w),
                                ),
                              ),
                              onPressed: _isLoading ? null : _onLoginPressed,
                              child: _isLoading
                                  ? const CircularProgressIndicator(
                                      color: Colors.white)
                                  : Text(
                                      "Login",
                                      style: TextStyle(
                                        fontSize: 17.sp,
                                        fontWeight: FontWeight.w600,
                                        letterSpacing: 1,
                                        color: Colors.white,
                                      ),
                                    ),
                            ),
                          ),
                        ),

                        // Spacer to push logo to bottom
                        const Spacer(),

                        // Spark logo - now part of scrollable content
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Padding(
                              padding: EdgeInsets.only(bottom: 2.h, top: 2.h),
                              child: Image.asset(
                                'assets/logo/spark-logo.png',
                                height: 4.h,
                              ),
                            ),
                          ],
                        ),

                        SizedBox(height: 1.5.h),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
