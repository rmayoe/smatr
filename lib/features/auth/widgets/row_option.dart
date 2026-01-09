import 'package:practae/constants/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

class RowOption extends StatelessWidget {
  final String asset;
  final VoidCallback? onTap;

  const RowOption({
    Key? key,
    required this.asset,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: IntrinsicWidth(
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            border: Border.all(
              width: 1,
              color: AppColors2.borderGray,
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          child: SvgPicture.asset(
            asset,
            width: 20,
            height: 20,
            fit: BoxFit.cover,
          ),
        ),
      ),
    );
  }
}
