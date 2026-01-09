import 'package:practae/constants/assets.dart';
import 'package:practae/features/auth/blocs/auth_bloc.dart';
import 'package:practae/features/auth/widgets/auth_option.dart';
import 'package:practae/features/auth/widgets/or_divider.dart';
import 'package:practae/features/auth/widgets/row_option.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SocialSignInButtons extends StatelessWidget {
  const SocialSignInButtons({
    required this.expanded,
    super.key,
  });

  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final authBloc = context.read<AuthBloc>();

    return Builder(
      builder: (context) {
        return expanded
            ? Column(
                children: [
                  AuthOption(
                    asset: AppAssets.google,
                    text: 'Sign In with Google',
                    onTap: authBloc.signInWithGoogle,
                  ),
                  const SizedBox(height: 20),
                  AuthOption(
                    asset: AppAssets.apple,
                    text: 'Sign In with Apple',
                    onTap: authBloc.signInWithApple,
                  ),
                  const SizedBox(height: 20),
                  const OrDivider(),
                ],
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  RowOption(
                    asset: AppAssets.google,
                    onTap: authBloc.signInWithGoogle,
                  ),
                  const SizedBox(width: 10),
                  RowOption(
                    asset: AppAssets.apple,
                    onTap: authBloc.signInWithApple,
                  ),
                ],
              );
      },
    );
  }
}
