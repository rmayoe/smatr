import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:practae/enums/cubit_status.dart';
import 'package:practae/features/agent/blocs/agent_bloc.dart';
import 'package:practae/routing/routes/route.dart';
import 'package:practae/shared/utils/app_colors.dart';
import 'package:practae/widgets/loading_indicator.dart';

class AgentSection extends StatelessWidget {
  const AgentSection({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AgentBloc, AgentState>(
      builder: (context, state) {
        if (state.status == CubitStatus.loading) {
          return const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(40),
              child: Center(child: LoadingIndicator()),
            ),
          );
        }

        if (state.agents.isEmpty) {
          return const SliverToBoxAdapter(child: _EmptyAgentState());
        }

        return SliverList(
          delegate: SliverChildBuilderDelegate((context, index) {
            final agent = state.agents[index];
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
              child: AgentCard(
                id: agent.id,
                title: agent.title,
                subtitle: agent.summary.summary,
                onTap: () => context.push(AppRoute.agentDetail.route(id: agent.id)),
              ),
            );
          }, childCount: state.agents.length),
        );
      },
    );
  }
}

class _EmptyAgentState extends StatelessWidget {
  const _EmptyAgentState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppColors.coral.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.smart_toy_outlined, size: 48, color: AppColors.coral),
            ),
            const SizedBox(height: 20),
            const Text(
              'No agents yet',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppColors.darkGray6,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Start a chat to create your first learning agent',
              style: TextStyle(fontSize: 14, color: AppColors.darkGray7),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class AgentCard extends StatelessWidget {
  final String id;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  const AgentCard({
    super.key,
    required this.id,
    required this.title,
    required this.subtitle,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.gray50, width: 1),
          boxShadow: [
            BoxShadow(
              color: AppColors.black.withOpacity(0.03),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.darkGray6,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppColors.darkGray7,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.lightGrey7,
                border: Border.all(color: AppColors.gray50, width: 1),
              ),
              child: const Icon(Icons.chevron_right_rounded, color: AppColors.darkGray7, size: 24),
            ),
          ],
        ),
      ),
    );
  }
}
