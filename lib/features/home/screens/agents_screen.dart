import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:practae/enums/cubit_status.dart';
import 'package:practae/features/agent/blocs/agent_bloc.dart';
import 'package:practae/features/agent/data/recommended_agents_data.dart';
import 'package:practae/features/home/widgets/agent_card.dart';
import 'package:practae/routing/routes/route.dart';
import 'package:practae/shared/utils/app_colors.dart';
import 'package:practae/shared/utils/app_fonts.dart';
import 'package:practae/shared/utils/app_images.dart';
import 'package:practae/shared/utils/string_extension.dart';

class AgentsScreen extends StatefulWidget {
  final VoidCallback onCreatePressed;

  const AgentsScreen({super.key, required this.onCreatePressed});

  @override
  State<AgentsScreen> createState() => _AgentsScreenState();
}

class _AgentsScreenState extends State<AgentsScreen> {
  String _filterMode = 'active';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                // Top bar with title and search
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.perm_contact_calendar_rounded,
                            size: 15,
                            color: AppColors.textLight,
                          ),
                          const SizedBox(width: 7),
                          Text(
                            'Agents',
                            style: AppFonts.bodyMedium(
                              color: AppColors.text,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          Spacer(),
                          SvgPicture.asset(AppImages.search),
                        ],
                      ),
                      const SizedBox(height: 17),
                      Row(
                        children: [
                          _FilterTab(
                            label: 'Active',
                            isSelected: _filterMode == 'active',
                            onTap: () => setState(() => _filterMode = 'active'),
                          ),
                          const SizedBox(width: 12),
                          _FilterTab(
                            label: 'Recommended',
                            isSelected: _filterMode == 'recommended',
                            onTap: () => setState(() => _filterMode = 'recommended'),
                          ),
                          const SizedBox(width: 12),
                          _FilterTab(
                            label: 'Retired',
                            isSelected: _filterMode == 'retired',
                            onTap: () => setState(() => _filterMode = 'retired'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Agents list
                Expanded(
                  child: _filterMode == 'recommended'
                      ? const _RecommendedAgentsList()
                      : BlocBuilder<AgentBloc, AgentState>(
                          builder: (context, state) {
                            if (state.status == CubitStatus.loading) {
                              return const Center(
                                child: CircularProgressIndicator(color: AppColors.coral),
                              );
                            }

                            final agents = _filterMode == 'active'
                                ? state.agents.where((a) => !a.isRetired).toList()
                                : state.agents.where((a) => a.isRetired).toList();

                            if (agents.isEmpty) {
                              return Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(24),
                                      decoration: BoxDecoration(
                                        color: AppColors.coral.withOpacity(0.1),
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.psychology_rounded,
                                        size: 48,
                                        color: AppColors.coral,
                                      ),
                                    ),
                                    const SizedBox(height: 20),
                                    Text(
                                      'No ${_filterMode} agents yet',
                                      style: AppFonts.bodyMedium(
                                        color: AppColors.text,
                                      ).copyWith(fontWeight: FontWeight.w600),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      _filterMode == 'active'
                                          ? 'Create your first agent to get started'
                                          : 'No retired agents',
                                      style: AppFonts.bodySmall(color: AppColors.text01),
                                    ),
                                  ],
                                ),
                              );
                            }

                            return ListView.separated(
                              padding: const EdgeInsets.only(
                                top: 12,
                                bottom: 130,
                                left: 20,
                                right: 20,
                              ),
                              itemCount: agents.length,
                              separatorBuilder: (context, index) => SizedBox(height: 30),
                              itemBuilder: (context, index) => AgentCard(
                                // TODO: ai should not generate name with @
                                name: agents[index].agentName.removeAll('@'),
                                description: agents[index].summary.summary,
                                profileImagePath: agents[index].profileImagePath,
                                profileImageUrl: agents[index].profileImageUrl,
                                onTap: () =>
                                    context.push(AppRoute.agentDetail.route(id: agents[index].id)),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
            // New Agent button
            Positioned(
              bottom: 60,
              left: 0,
              right: 0,
              child: Center(
                child: SizedBox(
                  width: 260,
                  height: 52,
                  child: FilledButton(
                    onPressed: widget.onCreatePressed,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.lightGrey7,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(40),
                        side: BorderSide(color: black01, width: 1),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.add_rounded, color: AppColors.purple, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          'New Agent',
                          style: AppFonts.bodyMedium(
                            color: AppColors.purple,
                          ).copyWith(fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterTab extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterTab({required this.label, required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.purple.withAlpha(10) : transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Color(0xFFDEDEDE)),
        ),
        child: Text(
          label,
          style: AppFonts.bodySmall(
            color: isSelected ? AppColors.purple : AppColors.text100,
          ).copyWith(fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}

class _RecommendedAgentsList extends StatelessWidget {
  const _RecommendedAgentsList();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AgentBloc, AgentState>(
      builder: (context, state) {
        // Filter out agents that user already follows (by agentName)
        final followedNames = state.agents.map((a) => a.agentName).toSet();
        final available = recommendedAgents
            .where((r) => !followedNames.contains(r.agentName))
            .toList();

        if (available.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppColors.coral.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_circle_outline_rounded,
                    size: 48,
                    color: AppColors.coral,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'All caught up!',
                  style: AppFonts.bodyMedium(
                    color: AppColors.text,
                  ).copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                Text(
                  'You\'re following all recommended agents',
                  style: AppFonts.bodySmall(color: AppColors.text01),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          itemCount: available.length,
          itemBuilder: (context, index) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _RecommendedAgentCard(data: available[index]),
          ),
        );
      },
    );
  }
}

class _RecommendedAgentCard extends StatelessWidget {
  final RecommendedAgentData data;

  const _RecommendedAgentCard({required this.data});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header row with icon and name
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: AppColors.coral.withOpacity(0.1),
                ),
                child: const Icon(Icons.auto_awesome, color: AppColors.coral, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      data.title,
                      style: AppFonts.bodySmall().copyWith(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 2),
                    Text(data.agentName, style: AppFonts.bodyXS(color: AppColors.text01)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Summary text
          Text(
            data.summaryText,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: AppFonts.bodySmall(color: AppColors.text01).copyWith(height: 1.4),
          ),
          const SizedBox(height: 12),
          // Preferred content chips (show first 3)
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: data.preferredContent.take(3).map((content) {
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.lightGrey7,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(content, style: AppFonts.bodyXS(color: AppColors.darkGray6)),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          // Follow button
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () {
                context.read<AgentBloc>().createFromRecommended(data);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Following ${data.agentName}'),
                    backgroundColor: AppColors.coral,
                    behavior: SnackBarBehavior.floating,
                    duration: const Duration(seconds: 2),
                  ),
                );
              },
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.coral,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              child: Text(
                'Follow',
                style: AppFonts.bodySmall(
                  color: AppColors.white,
                ).copyWith(fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
