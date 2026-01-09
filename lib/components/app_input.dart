import 'package:practae/shared/utils/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:ionicons/ionicons.dart';

class AppInput extends StatelessWidget {
  final String? label;
  final String placeholder;
  final String? error;
  final bool isPassword;
  final bool disabled;
  final int? maxLines;
  final TextEditingController? controller;
  final Color? backgroundColor;
  final Function(String)? onChanged;

  const AppInput({
    super.key,
    this.label,
    this.placeholder = '',
    this.error,
    this.isPassword = false,
    this.disabled = false,
    this.maxLines = 1,
    this.controller,
    this.backgroundColor = const Color(0x147E7E7E),
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null && label!.isNotEmpty)
          Text(
            label!,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
        if (label != null && label!.isNotEmpty) const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            border: Border.all(
              color: error != null ? Colors.red : const Color(0x477E7E7E),
              width: 1.5,
            ),
            borderRadius: BorderRadius.circular(12),
            color: disabled ? Colors.grey[200] : backgroundColor,
          ),
          child: TextField(
            controller: controller,
            cursorColor: AppColors.black100,
            enabled: !disabled,
            obscureText: isPassword,
            onChanged: onChanged,
            maxLines: maxLines,
            decoration: InputDecoration(
              hintText: placeholder,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                vertical: 14,
                horizontal: 16,
              ),
            ),
            style: TextStyle(
              color: disabled ? Colors.grey : Colors.black,
              fontSize: 16,
            ),
          ),
        ),
        if (error != null)
          Container(
            margin: const EdgeInsets.only(top: 5),
            padding: const EdgeInsets.symmetric(
              vertical: 4,
              horizontal: 8,
            ),
            decoration: BoxDecoration(
              color: const Color(0xFFFA8C8C).withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                const Icon(
                  Ionicons.warning_outline,
                  color: Color(0xFFF24F3A),
                  size: 16,
                ),
                const SizedBox(width: 6),
                Text(
                  error!,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFFF24F3A),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
