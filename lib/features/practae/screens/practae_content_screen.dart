import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:practae/di.dart';
import 'package:practae/features/practae/blocs/practae_content_cubit/practae_content_cubit.dart';
import 'package:practae/features/practae/widgets/article_content_view.dart';
import 'package:practae/features/practae/widgets/section_content_view.dart';
import 'package:practae/shared/data/repositories/practae_repository.dart';
import 'package:practae/shared/domain/models/content_data.dart';
import 'package:practae/shared/utils/app_colors.dart';
import 'package:practae/shared/utils/app_fonts.dart';
import 'package:practae/widgets/loading_indicator.dart';

class PractaeContentScreen extends StatelessWidget {
  final String practaeId;

  const PractaeContentScreen({super.key, required this.practaeId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => PractaeContentCubit(gi<PractaeRepository>())..loadPractae(practaeId),
      child: const _PractaeContentView(),
    );
  }
}

class _PractaeContentView extends StatelessWidget {
  const _PractaeContentView();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PractaeContentCubit, PractaeContentState>(
      builder: (context, state) {
        return Scaffold(
          backgroundColor: AppColors.white,
          appBar: _buildAppBar(context, state),
          body: _buildBody(context, state),
        );
      },
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context, PractaeContentState state) {
    return AppBar(
      backgroundColor: AppColors.white,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.darkGray6),
        onPressed: () => context.pop(),
      ),
      title: Text(
        state.practae?.title ?? 'Loading...',
        style: AppFonts.titleMedium(color: AppColors.darkGray6),
      ),
      centerTitle: true,
    );
  }

  Widget _buildBody(BuildContext context, PractaeContentState state) {
    switch (state.status) {
      case PractaeContentStatus.initial:
      case PractaeContentStatus.loading:
        return const Center(child: LoadingIndicator());

      case PractaeContentStatus.error:
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline_rounded, size: 64, color: AppColors.darkGray7),
              const SizedBox(height: 16),
              Text(
                state.errorMessage ?? 'An error occurred',
                style: AppFonts.bodyMedium(color: AppColors.darkGray7),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              TextButton(
                onPressed: () => context.pop(),
                child: Text('Go Back', style: AppFonts.bodyMedium(color: AppColors.coral)),
              ),
            ],
          ),
        );

      case PractaeContentStatus.loaded:
        final practae = state.practae;
        if (practae == null) {
          return const Center(child: Text('No content available'));
        }

        return switch (practae.content) {
          ArticleContentData article => ArticleContentView(article: article),
          SectionContentData sections => SectionContentView(sections: sections),
        };
    }
  }
}
