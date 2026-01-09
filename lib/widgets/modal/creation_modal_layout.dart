import 'package:practae/shared/utils/app_fonts.dart';
import 'package:flutter/material.dart';

class CreationModalLayout extends StatelessWidget {
  const CreationModalLayout({
    required this.child,
    required this.title,
    this.preview,
    super.key,
  });

  final String title;
  final Widget? preview;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (preview != null) ...[
          preview!,
          const SizedBox(height: 23),
        ],
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 6),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: const BorderRadius.all(Radius.circular(17)),
            border: Border.all(
              width: 1.29,
              color: const Color(0x26000000).withOpacity(0.15),
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0x19000000).withOpacity(0.1),
                offset: const Offset(0, 2.58),
                blurRadius: 3.87,
                spreadRadius: 0,
              ),
            ],
          ),
          child: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 20),
                Center(
                  child: Text(
                    title,
                    style: AppFonts.bodyMedium(),
                  ),
                ),
                const SizedBox(height: 18),
                const Divider(),
                child,
              ],
            ),
          ),
        ),
      ],
    );
  }
}
