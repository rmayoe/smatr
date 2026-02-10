import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:practae/enums/cubit_status.dart';
import 'package:practae/features/agent/data/recommended_agents_data.dart';
import 'package:practae/features/onboarding/blocs/follow_agents_bloc.dart';
import 'package:practae/routing/routes/route.dart';
import 'package:practae/shared/utils/app_colors.dart';
import 'package:practae/shared/utils/app_fonts.dart';
import 'package:practae/shared/utils/app_images.dart';

class FollowAgentsScreen extends StatelessWidget {
  const FollowAgentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(create: (_) => FollowAgentsBloc(), child: const _FollowAgentsView());
  }
}

class _FollowAgentsView extends StatelessWidget {
  const _FollowAgentsView();

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<FollowAgentsBloc, FollowAgentsState>(
      listenWhen: (prev, curr) => prev.status != curr.status,
      listener: (context, state) {
        if (state.status == CubitStatus.success) {
          context.go(AppRoute.home.route(), extra: {'showCreateAgentPopup': true});
        }
      },
      builder: (context, state) {
        final bloc = context.read<FollowAgentsBloc>();
        final selectedCount = state.selectedIndices.length;
        final canProceed = bloc.canProceed;

        return Scaffold(
          backgroundColor: AppColors.white,
          body: SafeArea(
            child: Column(
              children: [
                // Header
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Follow Your Agents',
                        style: AppFonts.titleMedium(color: AppColors.text),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Select at least ${FollowAgentsBloc.minRequired} agents to personalize your experience',
                        style: AppFonts.bodySmall(color: AppColors.text01),
                      ),
                      const SizedBox(height: 12),
                      // Progress indicator
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: canProceed
                                  ? AppColors.onlineGreen.withOpacity(0.1)
                                  : AppColors.purple.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              '$selectedCount/${FollowAgentsBloc.minRequired} selected',
                              style: AppFonts.bodySmall(
                                color: canProceed ? AppColors.onlineGreen : AppColors.purple,
                              ).copyWith(fontWeight: FontWeight.w600),
                            ),
                          ),
                          if (canProceed) ...[
                            const SizedBox(width: 8),
                            Icon(Icons.check_circle, color: AppColors.onlineGreen, size: 20),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),

                // Agent list
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: recommendedAgents.length,
                    itemBuilder: (context, index) {
                      final agent = recommendedAgents[index];
                      final isSelected = state.selectedIndices.contains(index);
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 25),
                        child: _FollowAgentCard(
                          data: agent,
                          isSelected: isSelected,
                          onTap: () => bloc.toggleSelection(index),
                        ),
                      );
                    },
                  ),
                ),

                // Next button (only visible when >= 5 selected)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  height: canProceed ? 90 : 0,
                  clipBehavior: Clip.none,
                  child: canProceed
                      ? Padding(
                          padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
                          child: SizedBox(
                            width: double.infinity,
                            child: FilledButton(
                              onPressed: state.status == CubitStatus.loading
                                  ? null
                                  : () => bloc.createSelectedAgents(),
                              style: FilledButton.styleFrom(
                                backgroundColor: AppColors.purple,
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: state.status == CubitStatus.loading
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : Text(
                                      'Next',
                                      style: AppFonts.bodyMedium(
                                        color: Colors.white,
                                      ).copyWith(fontWeight: FontWeight.w600),
                                    ),
                            ),
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _FollowAgentCard extends StatelessWidget {
  final RecommendedAgentData data;
  final bool isSelected;
  final VoidCallback onTap;

  const _FollowAgentCard({required this.data, required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isSelected ? AppColors.purple : AppColors.border,
            width: isSelected ? 2 : 1,
          ),
          boxShadow: [BoxShadow(offset: Offset(0, 5), blurRadius: 1, color: black007)],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Agent profile image
            _AgentProfileImage(agentName: data.agentName, profileImageUrl: data.profileImageUrl),
            const SizedBox(width: 12),
            // Content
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
                          data.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppFonts.bodySmall().copyWith(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(data.agentName, style: AppFonts.bodyXS(color: AppColors.text01)),
                  const SizedBox(height: 8),
                  Text(
                    data.summaryText,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppFonts.bodySmall(color: AppColors.text01).copyWith(height: 1.4),
                  ),
                  const SizedBox(height: 12),
                  // Preferred content chips
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: data.preferredContent.take(3).map((content) {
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
                ],
              ),
            ),
            const SizedBox(width: 8),
            // Selection indicator
            AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected ? AppColors.purple : Colors.transparent,
                border: Border.all(
                  color: isSelected ? AppColors.purple : Colors.grey.shade300,
                  width: 2,
                ),
              ),
              child: isSelected ? const Icon(Icons.check, color: Colors.white, size: 16) : null,
            ),
          ],
        ),
      ),
    );
  }
}

/// Private widget for agent profile image with fallback logic
class _AgentProfileImage extends StatelessWidget {
  const _AgentProfileImage({required this.agentName, this.profileImageUrl});

  final String agentName;
  final String? profileImageUrl;

  @override
  Widget build(BuildContext context) {
    ImageProvider imageProvider;

    if (profileImageUrl != null && profileImageUrl!.isNotEmpty) {
      imageProvider = NetworkImage(profileImageUrl!);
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
