import 'package:practae/constants/colors.dart';
import 'package:practae/constants/size_config.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

class AuthOption extends StatelessWidget {
  final String asset;
  final String text;
  final VoidCallback? onTap;

  const AuthOption({
    Key? key,
    required this.asset,
    required this.text,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 50,
        width: SizeConfig.safeBlockVertical * 35,
        decoration: BoxDecoration(
          border: Border.all(
            width: 1,
            color: AppColors2.borderGray,
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Padding(
          padding: EdgeInsets.only(left: SizeConfig.safeBlockHorizontal * 12),
          child: Row(
            children: [
              SvgPicture.asset(
                asset,
                width: 20,
                height: 20,
                fit: BoxFit.cover,
              ),
              const SizedBox(width: 10),
              Text(
                text,
                style: const TextStyle(
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
