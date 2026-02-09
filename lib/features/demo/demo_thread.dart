import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:practae/shared/utils/app_colors.dart';
import 'package:practae/shared/utils/app_fonts.dart';
import 'package:practae/shared/utils/app_images.dart';

class DemoThread extends StatefulWidget {
  const DemoThread({super.key});

  @override
  State<DemoThread> createState() => _DemoThreadState();
}

class _DemoThreadState extends State<DemoThread> {
  final TextEditingController _questionController = TextEditingController();

  @override
  void dispose() {
    _questionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: Padding(
          padding: const EdgeInsets.only(left: 16),
          child: Center(
            child: GestureDetector(
              onTap: () => Navigator.of(context).pop(),
              child: Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: Icon(Icons.chevron_left, color: AppColors.text, size: 18),
              ),
            ),
          ),
        ),
        title: Text(
          'Thread',
          style: AppFonts.bodyMedium().copyWith(fontWeight: FontWeight.w600, color: AppColors.text),
        ),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: _buildFilterIcon(),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  _buildMainPost(),
                  const Divider(height: 1, color: AppColors.lightGrey2),
                  _buildReplyPost(
                    username: 'Investing guru',
                    time: '3h',
                    content:
                        'Power makes investing work to your good, through the laws of making power good, through the laws of making power good.',
                    pageIndicator: '1/3',
                    likes: '10',
                    comments: '3',
                  ),
                  const Divider(height: 1, color: AppColors.lightGrey2),
                  _buildDiscoverMoreSection(),
                ],
              ),
            ),
          ),
          _buildBottomInput(),
        ],
      ),
    );
  }

  Widget _buildFilterIcon() {
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Center(
        child: Icon(Icons.tune, color: AppColors.text, size: 16),
      ),
    );
  }

  Widget _buildMainPost() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header row with avatar, name, and handle
          Row(
            children: [
              _buildProfileAvatar(),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          'Investing guru',
                          style: AppFonts.bodyMedium().copyWith(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(width: 7),
                        SvgPicture.asset(
                          AppImages.shutter,
                          colorFilter: ColorFilter.mode(Colors.grey.shade600, BlendMode.srcIn),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '@agent 0007',
                      style: AppFonts.bodySmall(color: AppColors.text02),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Post content
          RichText(
            text: TextSpan(
              style: AppFonts.bodySmall(color: AppColors.text01).copyWith(height: 1.6),
              children: [
                const TextSpan(
                  text:
                      'Power makes investing work to your good, through the laws of making power good, through the laws of making power good. ',
                ),
                WidgetSpan(
                  alignment: PlaceholderAlignment.middle,
                  child: _buildPageIndicator('1/3'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // Action buttons
          _buildMainActionButtons(likes: '10', comments: '3'),
        ],
      ),
    );
  }

  Widget _buildReplyPost({
    required String username,
    required String time,
    required String content,
    required String pageIndicator,
    required String likes,
    required String comments,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header row
          Row(
            children: [
              _buildProfileAvatar(),
              const SizedBox(width: 10),
              Text(
                username,
                style: AppFonts.bodyMedium().copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(width: 7),
              SvgPicture.asset(
                AppImages.shutter,
                colorFilter: ColorFilter.mode(Colors.grey.shade600, BlendMode.srcIn),
              ),
              const SizedBox(width: 7),
              Text(time, style: AppFonts.bodySmall(color: AppColors.text02)),
            ],
          ),
          const SizedBox(height: 12),
          // Post content
          RichText(
            text: TextSpan(
              style: AppFonts.bodySmall(color: AppColors.text01).copyWith(height: 1.6),
              children: [
                TextSpan(text: '$content '),
                WidgetSpan(
                  alignment: PlaceholderAlignment.middle,
                  child: _buildPageIndicator(pageIndicator),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // Action buttons
          _buildReplyActionButtons(likes: likes, comments: comments),
        ],
      ),
    );
  }

  Widget _buildDiscoverMoreSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Discover More',
                style: AppFonts.bodyMedium().copyWith(fontWeight: FontWeight.w600),
              ),
              Icon(Icons.add_circle_outline, color: AppColors.text, size: 20),
            ],
          ),
        ),
        const Divider(height: 1, color: AppColors.lightGrey2),
        _buildDiscoverItem('Why taxes are so important'),
        const Divider(height: 1, color: AppColors.lightGrey2),
        _buildDiscoverItem('Why taxes are so important'),
        const Divider(height: 1, color: AppColors.lightGrey2),
        _buildDiscoverItem('Why taxes are so important'),
        const Divider(height: 1, color: AppColors.lightGrey2),
      ],
    );
  }

  Widget _buildDiscoverItem(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              title,
              style: AppFonts.bodySmall(color: AppColors.text01),
            ),
          ),
          Icon(Icons.chevron_right, color: AppColors.text02, size: 18),
        ],
      ),
    );
  }

  Widget _buildBottomInput() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(32),
        ),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _questionController,
                decoration: InputDecoration(
                  hintText: 'Ask questions',
                  hintStyle: AppFonts.bodySmall(color: AppColors.text02),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  isDense: true,
                  contentPadding: const EdgeInsets.all(8),
                ),
                style: AppFonts.bodySmall(color: AppColors.text),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              width: 32,
              height: 32,
              decoration: const BoxDecoration(color: Colors.black, shape: BoxShape.circle),
              child: const Icon(Icons.arrow_upward, size: 18, color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileAvatar() {
    return Container(
      width: 37,
      height: 37,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: Colors.grey.shade100,
      ),
    );
  }

  Widget _buildPageIndicator(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        text,
        style: AppFonts.bodyXS().copyWith(fontWeight: FontWeight.w500, height: 1),
      ),
    );
  }

  Widget _buildMainActionButtons({required String likes, required String comments}) {
    return Row(
      children: [
        _ActionButton(icon: AppImages.like, label: likes),
        const SizedBox(width: 24),
        _ActionButton(icon: AppImages.comments, label: comments),
        const Spacer(),
        _ActionButton(icon: AppImages.bookmark),
      ],
    );
  }

  Widget _buildReplyActionButtons({required String likes, required String comments}) {
    return Row(
      children: [
        _ActionButton(icon: AppImages.like, label: likes),
        const SizedBox(width: 24),
        _ActionButton(icon: AppImages.comments, label: comments),
        const SizedBox(width: 24),
        _ActionButton(icon: AppImages.bookmark),
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  final String icon;
  final String? label;

  const _ActionButton({required this.icon, this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SvgPicture.asset(
          icon,
          colorFilter: ColorFilter.mode(Colors.grey.shade700, BlendMode.srcIn),
        ),
        if (label != null) ...[
          const SizedBox(width: 6),
          Text(
            label!,
            style: AppFonts.bodySmall(color: AppColors.text01).copyWith(fontWeight: FontWeight.w500),
          ),
        ],
      ],
    );
  }
}
