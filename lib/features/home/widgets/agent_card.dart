import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:practae/shared/utils/app_colors.dart';
import 'package:practae/shared/utils/app_fonts.dart';
import 'package:practae/shared/utils/app_images.dart';

class AgentCard extends StatelessWidget {
  const AgentCard({
    required this.name,
    required this.description,
    required this.onTap,
    this.profileImagePath,
    this.profileImageUrl,
    super.key,
  });

  final String name;
  final String description;
  final VoidCallback onTap;
  final String? profileImagePath;
  final String? profileImageUrl;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.border),
          boxShadow: [BoxShadow(offset: Offset(0, 5), blurRadius: 1, color: black007)],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _AgentProfileImage(
              agentName: name,
              imagePath: profileImagePath,
              fallbackUrl: profileImageUrl,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      SvgPicture.asset(
                        AppImages.user,
                        colorFilter: const ColorFilter.mode(Colors.black, BlendMode.srcIn),
                      ),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppFonts.bodySmall().copyWith(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppFonts.bodySmall(color: AppColors.text01).copyWith(height: 1.4),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: ['politics', 'law', 'english'].take(3).map((content) {
                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Text(content, style: AppFonts.bodyXS(color: AppColors.darkGray6)),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 15),
                  Row(
                    children: [
                      Row(
                        children: [
                          SvgPicture.asset(
                            AppImages.edit,
                            width: 12,
                            colorFilter: ColorFilter.mode(Colors.grey.shade700, BlendMode.srcIn),
                          ),
                          const SizedBox(width: 4),
                          Text('0 posts', style: AppFonts.bodySmall(color: AppColors.text01)),
                        ],
                      ),
                      const SizedBox(width: 20),
                      Row(
                        children: [
                          SvgPicture.asset(
                            AppImages.stats,
                            width: 12,
                            colorFilter: ColorFilter.mode(Colors.grey.shade700, BlendMode.srcIn),
                          ),
                          const SizedBox(width: 4),
                          Text('0%', style: AppFonts.bodySmall(color: AppColors.text01)),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Private widget for agent profile image with fallback logic
class _AgentProfileImage extends StatelessWidget {
  const _AgentProfileImage({
    required this.agentName,
    this.imagePath,
    this.fallbackUrl,
  });

  final String agentName;
  final String? imagePath;
  final String? fallbackUrl;

  @override
  Widget build(BuildContext context) {
    // Priority: 1) File image, 2) Unsplash URL, 3) Pravatar fallback
    ImageProvider imageProvider;

    if (imagePath != null && imagePath!.isNotEmpty) {
      final file = File(imagePath!);
      if (file.existsSync()) {
        imageProvider = FileImage(file);
      } else if (fallbackUrl != null && fallbackUrl!.isNotEmpty) {
        imageProvider = NetworkImage(fallbackUrl!);
      } else {
        final seed = agentName.hashCode.abs() % 1000;
        imageProvider = NetworkImage('https://i.pravatar.cc/150?u=$seed');
      }
    } else if (fallbackUrl != null && fallbackUrl!.isNotEmpty) {
      imageProvider = NetworkImage(fallbackUrl!);
    } else {
      final seed = agentName.hashCode.abs() % 1000;
      imageProvider = NetworkImage('https://i.pravatar.cc/150?u=$seed');
    }

    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: Colors.grey.shade100,
        image: DecorationImage(image: imageProvider, fit: BoxFit.cover),
      ),
    );
  }
}
