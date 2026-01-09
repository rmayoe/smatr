import 'package:practae/constants/colors.dart';
import 'package:flutter/material.dart';
import 'package:ionicons/ionicons.dart';

class SwitchToEmailButton extends StatelessWidget {
  const SwitchToEmailButton({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: 5,
        horizontal: 10,
      ),
      decoration: BoxDecoration(
        border: Border.all(
          width: 1,
          color: AppColors2.borderGray,
        ),
        borderRadius: BorderRadius.circular(10),
      ),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            'Sign Up with Email',
            style: TextStyle(
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(width: 10),
          Icon(
            Ionicons.chevron_down,
            size: 16,
          ),
        ],
      ),
    );
  }
}
