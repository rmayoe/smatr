import 'package:practae/constants/colors.dart';
import 'package:practae/constants/size_config.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:ionicons/ionicons.dart';

Future appBottomSheet({
  required BuildContext context,
  required String title,
  required Widget content,
  void Function(BuildContext ctx)? pop,
  double minHeight = 200,
}) {
  SizeConfig().init(context);

  return showModalBottomSheet(
    context: context,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(19),
      ),
    ),
    barrierColor: AppColors2.black.withOpacity(0.2),
    isScrollControlled: true,
    backgroundColor: AppColors2.white,
    builder: (context) => Container(
      constraints: BoxConstraints(
        minHeight: minHeight,
        maxHeight: SizeConfig.safeBlockVertical * 90,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(
            height: 10,
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(
                    Ionicons.close,
                    size: 20,
                  ),
                  highlightColor: Colors.transparent,
                  onPressed: () => pop != null ? pop(context) : context.pop(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 15),
          Flexible(
            child: SafeArea(
              child: SingleChildScrollView(child: content),
            ),
          ),
        ],
      ),
    ),
  );
}
