import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:practae/enums/cubit_status.dart';
import 'package:practae/features/home/blocs/todays_bloc/todays_bloc.dart';
import 'package:practae/routing/routes/route.dart';
import 'package:practae/shared/domain/models/practae_model.dart';
import 'package:practae/shared/utils/app_colors.dart';
import 'package:practae/shared/utils/app_fonts.dart';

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
              _SectionHeader(title: 'Current'),
              const SizedBox(height: 12),
              ...state.currentPractae.map(
                (p) => Padding(
                  padding: const EdgeInsets.only(bottom: 12, left: 20, right: 20),
                  child: _PractaeCard(practae: p),
                ),
              ),
            ],

            // Upcoming Section
            if (state.upcomingPractae.isNotEmpty) ...[
              const SizedBox(height: 24),
              _SectionHeader(title: 'Upcoming'),
              const SizedBox(height: 12),
              ...state.upcomingPractae.map(
                (p) => Padding(
                  padding: const EdgeInsets.only(bottom: 12, left: 20, right: 20),
                  child: _PractaeCard(practae: p),
                ),
              ),
            ],

            // Past Section
            if (state.pastPractae.isNotEmpty) ...[
              const SizedBox(height: 24),
              _SectionHeader(title: 'Past'),
              const SizedBox(height: 12),
              ...state.pastPractae.map(
                (p) => Padding(
                  padding: const EdgeInsets.only(bottom: 12, left: 20, right: 20),
                  child: _PractaeCard(practae: p),
                ),
              ),
            ],

            // Empty state
            if (state.currentPractae.isEmpty &&
                state.upcomingPractae.isEmpty &&
                state.pastPractae.isEmpty) ...[
              Padding(
                padding: const EdgeInsets.all(40),
                child: Center(
                  child: Text(
                    'No practae scheduled for today',
                    style: AppFonts.bodyMedium(color: AppColors.darkGray7),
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
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: AppColors.darkGray6,
        ),
      ),
    );
  }
}

class _PractaeCard extends StatelessWidget {
  final PractaeModel practae;

  const _PractaeCard({required this.practae});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push(AppRoute.practaeContent.route(id: practae.id)),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.gray50, width: 1),
          boxShadow: [
            BoxShadow(
              color: AppColors.black.withOpacity(0.03),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              practae.title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.darkGray6,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              practae.toLearn,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppColors.darkGray7,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.access_time_rounded, size: 16, color: AppColors.coral),
                const SizedBox(width: 6),
                Text(
                  _formatTime(practae.date),
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.coral,
                  ),
                ),
                const SizedBox(width: 16),
                Icon(Icons.timer_outlined, size: 16, color: AppColors.darkGray7),
                const SizedBox(width: 6),
                Text(
                  _formatDuration(practae.duration),
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: AppColors.darkGray7,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _formatTime(DateTime date) {
    final hour = date.hour > 12 ? date.hour - 12 : date.hour;
    final period = date.hour >= 12 ? 'PM' : 'AM';
    final minute = date.minute.toString().padLeft(2, '0');
    return '$hour:$minute $period';
  }

  String _formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);

    if (hours > 0 && minutes > 0) {
      return '${hours}h ${minutes}m';
    } else if (hours > 0) {
      return '${hours}h';
    } else {
      return '${minutes}m';
    }
  }
}

// Main Feed Card Widget
class MainFeedCard extends StatelessWidget {
  final String timeLabel;
  final String title;
  final String subtitle;
  final String? imageUrl;

  const MainFeedCard({
    super.key,
    required this.timeLabel,
    required this.title,
    required this.subtitle,
    this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.lightGrey9,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.gray50.withOpacity(0.5), width: 1),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withOpacity(0.04),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            timeLabel,
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.darkGray7),
          ),
          const SizedBox(height: 20),
          // Avatar Stack
          SizedBox(
            height: 100,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Main avatar
                Container(
                  width: 90,
                  height: 90,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [AppColors.coral, AppColors.coral3],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.coral.withOpacity(0.3),
                        blurRadius: 12,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Icon(Icons.person_rounded, color: AppColors.white, size: 44),
                ),
                // Secondary image overlay
                Positioned(
                  right: 100,
                  bottom: 5,
                  child: Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      color: AppColors.blue500,
                      border: Border.all(color: AppColors.white, width: 3),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.black.withOpacity(0.1),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Icon(Icons.fitness_center_rounded, color: AppColors.white, size: 24),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: AppColors.darkGray6,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: AppColors.darkGray7,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

// Upcoming Card Widget
class UpcomingCard extends StatelessWidget {
  final String daysLeft;
  final String title;
  final String subtitle;
  final String? imageUrl;

  const UpcomingCard({
    super.key,
    required this.daysLeft,
    required this.title,
    required this.subtitle,
    this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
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
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: AppColors.coral.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    daysLeft,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.coral,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.darkGray6,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: AppColors.darkGray7,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          // Avatar & image stack
          SizedBox(
            width: 70,
            height: 70,
            child: Stack(
              children: [
                Positioned(
                  left: 0,
                  child: Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [AppColors.green300, AppColors.blue500],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      border: Border.all(color: AppColors.white, width: 2),
                    ),
                    child: Icon(Icons.person_rounded, color: AppColors.white, size: 26),
                  ),
                ),
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      color: AppColors.yellow300,
                      border: Border.all(color: AppColors.white, width: 2),
                    ),
                    child: Icon(Icons.star_rounded, color: AppColors.white, size: 18),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Completed Card Widget
class CompletedCard extends StatelessWidget {
  final String title;
  final String content;

  const CompletedCard({super.key, required this.title, required this.content});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.gray50, width: 1),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withOpacity(0.03),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.onlineGreen.withOpacity(0.15),
                ),
                child: Icon(Icons.check_rounded, color: AppColors.onlineGreen, size: 18),
              ),
              const SizedBox(width: 12),
              Text(
                title,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.darkGray6,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: AppColors.lightGrey9,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.gray50.withOpacity(0.5), width: 1),
            ),
            child: Text(
              content,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppColors.darkGray7,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
