import 'package:practae/constants/assets.dart';
import 'package:practae/shared/utils/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

class ContextTextField extends StatelessWidget {
  const ContextTextField({
    required this.controller,
    this.focusNode,
    this.onChanged,
    this.margin,
    super.key,
  });

  final TextEditingController controller;
  final FocusNode? focusNode;
  final Function(String)? onChanged;
  final EdgeInsetsGeometry? margin;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin ?? const EdgeInsets.symmetric(horizontal: 18),
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 19),
      decoration: BoxDecoration(
        color: white,
        borderRadius: BorderRadius.circular(11),
        boxShadow: [
          BoxShadow(
            offset: const Offset(0, 2),
            blurRadius: 4,
            spreadRadius: 1,
            color: black.withAlpha(25),
          ),
        ],
      ),
      child: Row(
        children: [
          SvgPicture.asset(AppAssets.noteIcon, width: 20, height: 20),
          const SizedBox(width: 15),
          Expanded(
            child: TextField(
              controller: controller,
              focusNode: focusNode,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                height: 1.43,
                color: AppColors.text04,
              ),
              maxLines: null,
              decoration: const InputDecoration(
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                hintText: 'Add Context or Ideas...',
                isCollapsed: true,
                isDense: true,
              ),
              onTapOutside: (_) => focusNode?.unfocus(),
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }
}
