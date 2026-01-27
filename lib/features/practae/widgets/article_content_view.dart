import 'package:flutter/material.dart';
import 'package:markdown_widget/markdown_widget.dart';
import 'package:practae/shared/domain/models/content_data.dart';
import 'package:practae/shared/utils/app_colors.dart';
import 'package:practae/shared/utils/app_fonts.dart';
import 'package:practae/shared/utils/constants.dart';
import 'package:url_launcher/url_launcher.dart';

class ArticleContentView extends StatelessWidget {
  final ArticleContentData article;

  const ArticleContentView({super.key, required this.article});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Article title
          Text(article.title, style: AppFonts.titleLarge(color: AppColors.darkGray6)),
          const SizedBox(height: 8),
          // Divider
          Container(
            height: 4,
            width: 60,
            decoration: BoxDecoration(
              color: AppColors.coral,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 24),
          // Article body with Markdown rendering
          MarkdownBlock(data: article.body, selectable: true, config: _buildMarkdownConfig(isDark)),
          const SizedBox(height: 40),
          // Read completion indicator
          Center(
            child: Column(
              children: [
                Icon(
                  Icons.check_circle_outline_rounded,
                  size: 48,
                  color: AppColors.coral.withOpacity(0.5),
                ),
                const SizedBox(height: 8),
                Text('End of article', style: AppFonts.bodySmall(color: AppColors.darkGray7)),
              ],
            ),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  MarkdownConfig _buildMarkdownConfig(bool isDark) {
    return MarkdownConfig(
      configs: [
        // Headings
        H1Config(
          style: AppFonts.titleLarge(color: AppColors.darkGray6, fontWeight: bold),
        ),
        H2Config(
          style: AppFonts.titleMedium(
            color: AppColors.darkGray6,
            fontWeight: bold,
          ).copyWith(fontSize: 20),
        ),
        H3Config(
          style: AppFonts.titleMedium(color: AppColors.darkGray6, fontWeight: semiBold),
        ),
        H4Config(
          style: AppFonts.bodyLarge(color: AppColors.darkGray6, fontWeight: semiBold),
        ),
        H5Config(
          style: AppFonts.bodyMedium(color: AppColors.darkGray6, fontWeight: semiBold),
        ),
        H6Config(
          style: AppFonts.bodySmall(color: AppColors.darkGray6, fontWeight: semiBold),
        ),

        // Paragraph
        PConfig(
          textStyle: AppFonts.bodyLarge(
            color: AppColors.darkGray7,
            fontWeight: regular,
          ).copyWith(height: 1.7),
        ),

        // Links
        LinkConfig(
          style: AppFonts.bodyLarge(
            color: AppColors.coral,
          ).copyWith(decoration: TextDecoration.underline, decorationColor: AppColors.coral),
          onTap: (url) {
            launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
          },
        ),

        // Code blocks
        PreConfig(
          decoration: BoxDecoration(
            color: AppColors.lightGrey7,
            borderRadius: BorderRadius.circular(8),
          ),
          padding: const EdgeInsets.all(16),
          textStyle: const TextStyle(
            fontFamily: 'monospace',
            fontSize: 14,
            color: AppColors.darkGray6,
          ),
        ),
        CodeConfig(
          style: TextStyle(
            fontFamily: 'monospace',
            fontSize: 14,
            color: AppColors.darkGray6,
            backgroundColor: AppColors.lightGrey7,
          ),
        ),

        // Blockquote
        BlockquoteConfig(textColor: AppColors.darkGray7, sideColor: AppColors.coral),

        // Lists
        ListConfig(
          marker: (isOrdered, depth, index) {
            if (isOrdered) {
              return Text('${index + 1}.', style: AppFonts.bodyLarge(color: AppColors.darkGray7));
            }
            return Container(
              width: 6,
              height: 6,
              margin: const EdgeInsets.only(top: 8, right: 8),
              decoration: BoxDecoration(color: AppColors.darkGray7, shape: BoxShape.circle),
            );
          },
        ),

        // Horizontal rule
        HrConfig(color: AppColors.gray100, height: 1),

        // Table
        TableConfig(
          headerStyle: AppFonts.bodyMedium(color: AppColors.darkGray6, fontWeight: semiBold),
          bodyStyle: AppFonts.bodyMedium(color: AppColors.darkGray7),
          border: TableBorder.all(color: AppColors.gray100),
        ),

        // Images
        ImgConfig(
          builder: (url, attributes) {
            return ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(
                url,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.lightGrey7,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.broken_image_outlined, color: AppColors.darkGray7),
                        const SizedBox(width: 8),
                        Text(
                          'Image failed to load',
                          style: AppFonts.bodySmall(color: AppColors.darkGray7),
                        ),
                      ],
                    ),
                  );
                },
              ),
            );
          },
        ),
      ],
    );
  }
}
