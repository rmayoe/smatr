import 'package:practae/constants/assets.dart';
import 'package:practae/shared/utils/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class CustomAppbar extends StatefulWidget {
  final String title;
  final String description;
  final GestureTapCallback onBackPressed;
  final GestureTapCallback onAdjustPropertiesPressed;
  final GestureTapCallback onMenuPressed;
  final Color iconColor;
  final String iconPath;
  final double iconSize;
  final bool iconIsCircle;

  const CustomAppbar({
    super.key,
    required this.title,
    required this.description,
    required this.onBackPressed,
    required this.onAdjustPropertiesPressed,
    required this.onMenuPressed,
    required this.iconColor,
    required this.iconPath,
    this.iconSize = 35,
    this.iconIsCircle = true,
  });

  @override
  State<CustomAppbar> createState() => _CustomAppbarState();
}

class _CustomAppbarState extends State<CustomAppbar> {
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: white,
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 3, 19, 0),
            child: Row(
              children: [
                GestureDetector(
                  onTap: widget.onBackPressed,
                  child: SvgPicture.asset(AppAssets.caretLeft),
                ),
                const Spacer(),
                GestureDetector(
                  onTap: widget.onAdjustPropertiesPressed,
                  child: SvgPicture.asset(AppAssets.adjustProperties),
                ),
                const SizedBox(width: 26),
                GestureDetector(
                  onTap: widget.onMenuPressed,
                  child: SvgPicture.asset(AppAssets.menu),
                ),
              ],
            ),
          ),
          const SizedBox(height: 29),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 21),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: black,
                      ),
                    ),
                    const SizedBox(height: 11),
                    Text(
                      widget.description,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: AppColors.text02,
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                SizedBox.square(
                  dimension: widget.iconSize,
                  child: Container(
                    // padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      shape: widget.iconIsCircle
                          ? BoxShape.circle
                          : BoxShape.rectangle,
                      color: widget.iconColor,
                      borderRadius:
                          widget.iconIsCircle ? null : BorderRadius.circular(7),
                      border: Border.all(color: widget.iconColor, width: 0.5),
                    ),
                    alignment: Alignment.center,
                    child: ColorFiltered(
                      colorFilter: const ColorFilter.mode(
                        Colors.white,
                        BlendMode.srcIn,
                      ),
                      child: SvgPicture.asset(
                        widget.iconPath.isEmpty
                            ? 'assets/board_icons/1.svg'
                            : widget.iconPath,
                        width: 18,
                      ),
                    ),
                  ),
                )
              ],
            ),
          ),
          Container(
            color: AppColors.lightGrey2,
            width: MediaQuery.sizeOf(context).width,
            height: 1,
          ),
        ],
      ),
    );
  }
}
