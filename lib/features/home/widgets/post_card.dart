import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:practae/shared/domain/models/post_model.dart';
import 'package:practae/shared/utils/app_colors.dart';
import 'package:practae/shared/utils/app_fonts.dart';
import 'package:practae/shared/utils/app_images.dart';
import 'package:url_launcher/url_launcher.dart';

/// Social media style post card for the feed
class PostCard extends StatelessWidget {
  final PostModel post;
  final String? content;
  final int? contentIndex;

  final bool threadView;
  final VoidCallback? onTap;
  final VoidCallback? onLike;
  final VoidCallback? onComment;
  final VoidCallback? onBookmark;
  final String? agentProfileImagePath;
  final String? agentProfileImageUrl;

  const PostCard({
    required this.post,
    this.threadView = false,
    this.content,
    this.contentIndex,

    this.onTap,
    this.onLike,
    this.onComment,
    this.onBookmark,
    this.agentProfileImagePath,
    this.agentProfileImageUrl,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Agent Avatar
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _AgentAvatar(
                  agentName: post.agentName,
                  profileImagePath: agentProfileImagePath,
                  profileImageUrl: agentProfileImageUrl,
                ),
                const SizedBox(width: 10),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _PostHeader(agentName: post.agentName, date: post.date),
                    const SizedBox(height: 5),
                    Align(
                      alignment: Alignment.topLeft,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(maxWidth: 250),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Flexible(
                              child: Text(
                                post.question ?? post.title,
                                overflow: TextOverflow.ellipsis,
                                style: AppFonts.bodySmall(color: AppColors.textLight),
                              ),
                            ),
                            const SizedBox(width: 5),
                            Icon(Icons.arrow_forward_ios, size: 10, color: AppColors.textLight),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 5),
            // Content Column
            Padding(
              padding: EdgeInsets.only(left: threadView ? 0 : 47),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Content with inline thread indicator
                  _PostContent(
                    content: content ?? post.previewText,
                    isThread: post.isThread,
                    threadLength: post.threadLength,
                    threadIndex: contentIndex,
                  ),

                  // Show image only on main post (first post in thread)
                  if (post.hasImage && contentIndex == null) ...[
                    const SizedBox(height: 12),
                    _PostImage(imagePath: post.imagePath!),
                  ],

                  // Show search result link card if present
                  if (post.hasSearchResult) ...[
                    const SizedBox(height: 12),
                    _SearchResultCard(url: post.searchResultUrl!, title: post.searchResultTitle),
                  ],

                  const SizedBox(height: 10),

                  // Action buttons
                  _ActionButtons(
                    post: post,
                    onLike: onLike,
                    onComment: onComment,
                    onBookmark: onBookmark,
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

/// Agent avatar with first letter of username
class _AgentAvatar extends StatelessWidget {
  final String agentName;
  final String? profileImagePath;
  final String? profileImageUrl;

  const _AgentAvatar({required this.agentName, this.profileImagePath, this.profileImageUrl});

  @override
  Widget build(BuildContext context) {
    // Priority: 1) File image, 2) Unsplash URL, 3) Pravatar fallback
    ImageProvider imageProvider;

    if (profileImagePath != null && profileImagePath!.isNotEmpty) {
      final file = File(profileImagePath!);
      if (file.existsSync()) {
        imageProvider = FileImage(file);
      } else if (profileImageUrl != null && profileImageUrl!.isNotEmpty) {
        imageProvider = NetworkImage(profileImageUrl!);
      } else {
        final seed = agentName.hashCode.abs() % 1000;
        imageProvider = NetworkImage('https://i.pravatar.cc/150?u=$seed');
      }
    } else if (profileImageUrl != null && profileImageUrl!.isNotEmpty) {
      imageProvider = NetworkImage(profileImageUrl!);
    } else {
      final seed = agentName.hashCode.abs() % 1000;
      imageProvider = NetworkImage('https://i.pravatar.cc/150?u=$seed');
    }

    return Container(
      width: 37,
      height: 37,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: Colors.grey.shade100,
        image: DecorationImage(image: imageProvider, fit: BoxFit.cover),
        boxShadow: [BoxShadow(offset: Offset(0, 5), blurRadius: 1, color: black015)],
      ),
    );
  }
}

/// Post header with username and time
class _PostHeader extends StatelessWidget {
  final String agentName;
  final DateTime date;

  const _PostHeader({required this.agentName, required this.date});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(agentName, style: AppFonts.bodyMedium().copyWith(fontWeight: FontWeight.w600)),
        const SizedBox(width: 7),
        SvgPicture.asset(
          AppImages.shutter,
          colorFilter: ColorFilter.mode(Colors.grey.shade600, BlendMode.srcIn),
        ),
        const SizedBox(width: 7),
        Text(_formatTimeAgo(date), style: AppFonts.bodySmall(color: AppColors.text02)),
      ],
    );
  }

  String _formatTimeAgo(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays > 7) {
      return '${(difference.inDays / 7).floor()}w';
    } else if (difference.inDays > 0) {
      return '${difference.inDays}d';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m';
    } else {
      return 'now';
    }
  }
}

/// Post content with inline thread indicator and "See more" functionality
class _PostContent extends StatefulWidget {
  final String content;
  final bool isThread;
  final int threadLength;
  final int? threadIndex;

  /// Maximum character length before truncation
  static const int maxLength = 200;

  const _PostContent({
    required this.content,
    required this.isThread,
    required this.threadIndex,
    required this.threadLength,
  });

  @override
  State<_PostContent> createState() => _PostContentState();
}

class _PostContentState extends State<_PostContent> {
  bool _isExpanded = false;

  bool get _shouldTruncate => widget.content.length > _PostContent.maxLength;

  bool get _showSeeMore => _shouldTruncate && !_isExpanded;

  String get _displayContent {
    if (_showSeeMore) {
      return '${widget.content.substring(0, _PostContent.maxLength).trimRight()}...';
    }
    return widget.content;
  }

  @override
  Widget build(BuildContext context) {
    final textStyle = AppFonts.bodySmall(color: AppColors.text200).copyWith(height: 1.6);

    if (!widget.isThread) {
      return RichText(
        text: TextSpan(
          style: textStyle,
          children: [
            TextSpan(text: _displayContent),
            if (_showSeeMore) ...[
              const TextSpan(text: ' '),
              WidgetSpan(
                alignment: PlaceholderAlignment.middle,
                child: GestureDetector(
                  onTap: () => setState(() => _isExpanded = true),
                  child: Text(
                    'See more',
                    style: AppFonts.bodySmall(
                      color: AppColors.purple,
                    ).copyWith(fontWeight: FontWeight.w500),
                  ),
                ),
              ),
            ],
          ],
        ),
      );
    }

    return RichText(
      text: TextSpan(
        style: textStyle.copyWith(fontSize: 13),
        children: [
          TextSpan(text: _displayContent),
          if (_showSeeMore) ...[
            const TextSpan(text: ' '),
            WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: GestureDetector(
                onTap: () => setState(() => _isExpanded = true),
                child: Text(
                  'See more',
                  style: AppFonts.bodySmall(
                    color: AppColors.purple,
                  ).copyWith(fontWeight: FontWeight.w500),
                ),
              ),
            ),
          ],
          const TextSpan(text: ' '),
          WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
              decoration: BoxDecoration(
                color: const Color(0xFFEEEEEE),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '${widget.threadIndex ?? '1'}/${widget.threadLength}',
                style: AppFonts.bodyXS(
                  color: AppColors.text100,
                ).copyWith(fontWeight: FontWeight.w500, height: 1),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Action buttons (like, comments, bookmark)
class _ActionButtons extends StatelessWidget {
  final PostModel post;
  final VoidCallback? onLike;
  final VoidCallback? onComment;
  final VoidCallback? onBookmark;

  const _ActionButtons({required this.post, this.onLike, this.onComment, this.onBookmark});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _ActionButton(
          icon: AppImages.like,
          label: post.likeCount > 0 ? '${post.likeCount}' : null,
          onTap: onLike,
          isActive: post.isLikedByUser,
          activeColor: AppColors.coral,
        ),
        const SizedBox(width: 24),
        _ActionButton(
          icon: AppImages.comments,
          label: post.commentCount > 0 ? '${post.commentCount}' : null,
          onTap: onComment,
        ),
        const SizedBox(width: 24),
        _ActionButton(
          icon: AppImages.bookmark,
          onTap: onBookmark,
          isActive: post.isBookmarkedByUser,
          activeColor: AppColors.purple,
        ),
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  final String icon;
  final String? label;
  final VoidCallback? onTap;
  final bool isActive;
  final Color? activeColor;

  const _ActionButton({
    required this.icon,
    this.label,
    this.onTap,
    this.isActive = false,
    this.activeColor,
  });

  @override
  Widget build(BuildContext context) {
    final color = isActive ? (activeColor ?? AppColors.coral) : AppColors.text100;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            SvgPicture.asset(icon, colorFilter: ColorFilter.mode(color, BlendMode.srcIn)),
            if (label != null) ...[
              const SizedBox(width: 6),
              Text(
                label!,
                style: AppFonts.bodySmall(color: color).copyWith(fontWeight: FontWeight.w500),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Widget to display post image from file
class _PostImage extends StatelessWidget {
  final String imagePath;

  const _PostImage({required this.imagePath});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Image.file(
        File(imagePath),
        fit: BoxFit.cover,
        width: double.infinity,
        errorBuilder: (_, __, ___) => const SizedBox.shrink(),
      ),
    );
  }
}

/// Widget to display search result as a clickable link card
class _SearchResultCard extends StatelessWidget {
  final String url;
  final String? title;

  const _SearchResultCard({required this.url, this.title});

  @override
  Widget build(BuildContext context) {
    // Extract domain from URL for display
    final uri = Uri.tryParse(url);
    final domain = uri?.host ?? url;

    return GestureDetector(
      onTap: () => _launchUrl(url),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.gray200.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.gray200.withOpacity(0.3), width: 1),
        ),
        child: Row(
          children: [
            // Link icon
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.gray200.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(Icons.link_rounded, color: AppColors.coral, size: 20),
            ),
            const SizedBox(width: 12),
            // Title and domain
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (title != null && title!.isNotEmpty)
                    Text(
                      title!,
                      style: AppFonts.bodySmall(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  Text(
                    domain,
                    style: AppFonts.bodyXS(color: AppColors.text02),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            // External link indicator
            Icon(Icons.open_in_new_rounded, color: AppColors.text02, size: 16),
          ],
        ),
      ),
    );
  }

  Future<void> _launchUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }
}
