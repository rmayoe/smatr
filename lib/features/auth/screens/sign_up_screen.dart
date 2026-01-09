import 'package:practae/components/app_button.dart';
import 'package:practae/components/app_input.dart';
import 'package:practae/constants/size_config.dart';
import 'package:practae/enums/cubit_status.dart';
import 'package:practae/features/auth/blocs/auth_bloc.dart';
import 'package:practae/features/auth/widgets/social_sign_in_buttons.dart';
import 'package:practae/features/auth/widgets/switch_to_email_button.dart';
import 'package:practae/features/onboarding/widgets/onboarding_bg_base.dart';
import 'package:practae/routing/routes/route.dart';
import 'package:practae/shared/authentication/auth_status.dart';
import 'package:practae/shared/utils/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class SignUp extends StatefulWidget {
  const SignUp({super.key});

  @override
  State<SignUp> createState() => _SignUpState();
}

class _SignUpState extends State<SignUp> {
  final AuthBloc authBloc = AuthBloc();

  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  String? errorMessage;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return BlocProvider.value(
      value: authBloc,
      child: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state.status == CubitStatus.error) {
            setState(() {
              errorMessage = state.errorMessage;
            });
          } else if (state.status == CubitStatus.success &&
              state.authStatus == AuthStatus.authenticated) {
            context.replace(AppRoute.home.route());
          }
        },
        child: Scaffold(
          backgroundColor: AppColors.white,
          body: Stack(
            children: [
              const OnboardingBgBase(),
              Container(
                alignment: Alignment.center,
                padding: EdgeInsets.only(top: SizeConfig.safeBlockVertical * 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const Text(
                      'Sign Up',
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 25,
                      ),
                    ),
                    const SizedBox(height: 30),
                    if (errorMessage != null)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Text(
                          errorMessage!,
                          style: const TextStyle(
                            color: Colors.red,
                            fontSize: 14,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    const SizedBox(height: 10),
                    const SocialSignInButtons(expanded: false),
                    const SizedBox(height: 20),
                    IntrinsicWidth(
                      child: GestureDetector(
                        onTap: () {
                          // Handle switching to email sign-up
                        },
                        child: const SwitchToEmailButton(),
                      ),
                    ),
                    SizedBox(
                      width: SizeConfig.safeBlockVertical * 40,
                      child: Column(
                        children: [
                          const SizedBox(height: 30),
                          AppInput(
                            controller: _emailController,
                            placeholder: "Email",
                            backgroundColor: AppColors.white,
                          ),
                          const SizedBox(height: 20),
                          AppInput(
                            controller: _passwordController,
                            placeholder: "Password",
                            isPassword: true,
                            backgroundColor: AppColors.white,
                          ),
                          const SizedBox(height: 30),
                          AppButton(
                            onPressed: () {
                              _handleSignUp(context);
                            },
                            label: "Sign Up",
                            primaryColor: AppColors.coral,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text("Already have an account?"),
                        TextButton(
                          onPressed: () {
                            context.pop();
                          },
                          child: const Text(
                            "Sign In",
                            style: TextStyle(
                              color: AppColors.coral,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _handleSignUp(BuildContext context) {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      setState(() {
        errorMessage = "Email and password cannot be empty.";
      });
      return;
    }

    setState(() {
      errorMessage = null;
    });

    authBloc.signUp(email, password);
  }
}
