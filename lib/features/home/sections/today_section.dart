import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:practae/enums/cubit_status.dart';
import 'package:practae/features/home/blocs/todays_bloc/todays_bloc.dart';
import 'package:practae/routing/routes/route.dart';
import 'package:practae/shared/domain/models/practae_model.dart';
import 'package:practae/shared/utils/app_colors.dart';
import 'package:practae/shared/utils/app_fonts.dart';
import 'package:practae/shared/utils/constants.dart';

class TodaySection extends StatefulWidget {
  const TodaySection({super.key});

  @override
  State<TodaySection> createState() => _TodaySectionState();
}

class _TodaySectionState extends State<TodaySection> {
  @override
  void initState() {
    super.initState();
    context.read<TodaysBloc>().loadTodaysSections();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TodaysBloc, TodaysState>(
      builder: (context, state) {
        if (state.status == CubitStatus.loading) {
          return const SliverToBoxAdapter(
            child: Center(
              child: Padding(
                padding: EdgeInsets.all(40),
                child: CircularProgressIndicator(color: AppColors.coral),
              ),
            ),
          );
        }

        return SliverList(
          delegate: SliverChildListDelegate([
            // Current Section
            if (state.currentPractae.isNotEmpty) ...[
              const _SectionHeader(title: 'Current'),
              const SizedBox(height: 12),
              ...state.currentPractae.map(
                (p) => Padding(
                  padding: const EdgeInsets.only(bottom: 12, left: 17, right: 17),
                  child: _PractaeCard(practae: p, isCurrent: true),
                ),
              ),
            ],

            // Upcoming Section
            if (state.upcomingPractae.isNotEmpty) ...[
              const SizedBox(height: 24),
              const _SectionHeader(title: 'Upcoming'),
              const SizedBox(height: 12),
              ...state.upcomingPractae.map(
                (p) => Padding(
                  padding: const EdgeInsets.only(bottom: 12, left: 17, right: 17),
                  child: _PractaeCard(practae: p, isCurrent: false),
                ),
              ),
            ],

            // Empty state
            if (state.currentPractae.isEmpty && state.upcomingPractae.isEmpty) ...[
              Padding(
                padding: const EdgeInsets.all(40),
                child: Center(
                  child: Text(
                    'No practae scheduled',
                    style: AppFonts.bodyMedium(color: AppColors.text02),
                  ),
                ),
              ),
            ],
          ]),
        );
      },
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 0, 17, 0),
      child: Text(
        title,
        style: AppFonts.bodyMedium(color: AppColors.text, fontWeight: semiBold),
      ),
    );
  }
}

class _PractaeCard extends StatelessWidget {
  const _PractaeCard({required this.practae, this.isCurrent = true});

  final PractaeModel practae;
  final bool isCurrent;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push(AppRoute.practaeContent.route(id: practae.id)),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(practae.agentTitle, style: AppFonts.bodySmall(color: AppColors.text02)),
                      const SizedBox(height: 7),
                      Text(practae.title, style: AppFonts.bodyMedium()),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          if (isCurrent) ...[
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.grey.shade100,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: black02),
                              ),
                              child: Text(
                                _formatDuration(practae.duration),
                                style: AppFonts.bodyXS(),
                              ),
                            ),
                            const SizedBox(width: 8),
                          ],
                          Text('@${_formatTime(practae.date)}', style: AppFonts.bodyXS()),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.grey.shade300, width: 2),
                  ),
                ),
              ],
            ),
            if (isCurrent) ...[
              const SizedBox(height: 12),
              Text(
                practae.toLearn,
                style: AppFonts.bodySmall(color: AppColors.text01).copyWith(height: 1.6),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _formatTime(DateTime date) {
    final hour = date.hour > 12 ? date.hour - 12 : (date.hour == 0 ? 12 : date.hour);
    final period = date.hour >= 12 ? 'pm' : 'am';
    final minute = date.minute.toString().padLeft(2, '0');
    return '$hour:$minute$period';
  }

  String _formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);

    if (hours > 0 && minutes > 0) {
      return '${hours}h ${minutes}m';
    } else if (hours > 0) {
      return '${hours}h';
    } else {
      return '$minutes mins';
    }
  }
}
