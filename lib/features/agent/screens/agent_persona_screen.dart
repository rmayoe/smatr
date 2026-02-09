import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:practae/enums/cubit_status.dart';
import 'package:practae/features/agent/logic/agent_creation_cubit.dart';
import 'package:practae/features/agent/widgets/agent_creation_widgets.dart';
import 'package:practae/shared/utils/app_colors.dart';
import 'package:practae/shared/utils/app_fonts.dart';
import 'package:practae/shared/utils/app_images.dart';
import 'package:practae/shared/utils/constants.dart';

/// AI-DESC: Agent persona screen displays the AI-generated persona traits
/// including an editable profile image, username, and persona description.
/// Replaces the old AgentReadyScreen with a more interactive experience.
class AgentPersonaScreen extends StatefulWidget {
  const AgentPersonaScreen({super.key});

  @override
  State<AgentPersonaScreen> createState() => _AgentPersonaScreenState();
}

class _AgentPersonaScreenState extends State<AgentPersonaScreen> {
  late TextEditingController _usernameController;
  late TextEditingController _descriptionController;

  @override
  void initState() {
    super.initState();
    final state = context.read<AgentCreationCubit>().state;
    _usernameController = TextEditingController(text: state.personaUsername);
    _descriptionController = TextEditingController(text: state.personaDescription);
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _createAgent() async {
    final cubit = context.read<AgentCreationCubit>();
    
    // Apply any pending text changes
    cubit.updatePersonaUsername(_usernameController.text);
    cubit.updatePersonaDescription(_descriptionController.text);
    
    final agent = await cubit.createAgent();

    if (agent != null && mounted) {
      Navigator.of(context).pop(agent);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AgentCreationCubit, AgentCreationState>(
      listenWhen: (previous, current) =>
          previous.personaUsername != current.personaUsername ||
          previous.personaDescription != current.personaDescription,
      listener: (context, state) {
        // Update controllers when persona data arrives from AI
        if (_usernameController.text.isEmpty && state.personaUsername.isNotEmpty) {
          _usernameController.text = state.personaUsername;
        }
        if (_descriptionController.text.isEmpty && state.personaDescription.isNotEmpty) {
          _descriptionController.text = state.personaDescription;
        }
      },
      builder: (context, state) {
        final isCreating = state.status == CubitStatus.loading;

        if (isCreating) {
          return const AgentCreationLoadingState(message: 'Creating your agent...');
        }

        return Scaffold(
          backgroundColor: agentCreationBackgroundColor,
          body: SafeArea(
            child: Column(
              children: [
                AgentCreationHeader(
                  progress: 1.0,
                  onClose: () => Navigator.of(context).maybePop(),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 27),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 20),
                        SvgPicture.asset(AppImages.squid),
                        const SizedBox(height: 16),
                        const AgentCreationQuestionBox(
                          text: 'Meet your new agent!',
                        ),
                        const SizedBox(height: 32),
                        // Profile image section
                        _buildProfileImageSection(state),
                        const SizedBox(height: 24),
                        // Username field
                        _buildUsernameField(state),
                        const SizedBox(height: 16),
                        // Agent title (read-only)
                        Center(
                          child: Text(
                            state.agentTitle,
                            style: AppFonts.bodyMedium(color: AppColors.text02),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        const SizedBox(height: 24),
                        // Description field
                        _buildDescriptionField(state),
                        if (state.errorMessage != null) ...[
                          const SizedBox(height: 16),
                          Center(
                            child: Text(
                              state.errorMessage!,
                              style: AppFonts.bodySmall(color: Colors.red),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ],
                        const SizedBox(height: 32),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 24, right: 24, bottom: 32),
                  child: AgentCreationNextButton(
                    onTap: state.isPersonaReady ? _createAgent : () {},
                    label: 'Create Agent',
                    icon: Icons.check,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildProfileImageSection(AgentCreationState state) {
    return Center(
      child: GestureDetector(
        onTap: state.isRegeneratingImage
            ? null
            : () => context.read<AgentCreationCubit>().regenerateProfileImage(),
        child: Stack(
          children: [
            _buildProfileImage(state),
            // Regenerate overlay button
            Positioned(
              bottom: 0,
              right: 0,
              child: Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: AppColors.purple,
                  shape: BoxShape.circle,
                  border: Border.all(color: white, width: 2),
                ),
                child: state.isRegeneratingImage
                    ? const Padding(
                        padding: EdgeInsets.all(6),
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: white,
                        ),
                      )
                    : const Icon(
                        Icons.refresh,
                        size: 16,
                        color: white,
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileImage(AgentCreationState state) {
    if (state.isPersonaLoading) {
      return Container(
        width: 100,
        height: 100,
        decoration: BoxDecoration(
          color: Colors.grey.shade200,
          shape: BoxShape.circle,
        ),
        child: const Center(
          child: CircularProgressIndicator(color: AppColors.purple),
        ),
      );
    }

    if (state.profileImageData != null) {
      return Container(
        width: 100,
        height: 100,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.border, width: 2),
          image: DecorationImage(
            image: MemoryImage(state.profileImageData!),
            fit: BoxFit.cover,
          ),
        ),
      );
    }

    // Fallback placeholder
    return Container(
      width: 100,
      height: 100,
      decoration: BoxDecoration(
        color: AppColors.purple.withOpacity(0.1),
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.purple, width: 2),
      ),
      child: Center(
        child: Text(
          _getInitials(state.personaUsername.isNotEmpty ? state.personaUsername : state.agentName),
          style: AppFonts.titleLarge(color: AppColors.purple, fontWeight: bold),
        ),
      ),
    );
  }

  Widget _buildUsernameField(AgentCreationState state) {
    if (state.isPersonaLoading) {
      return Center(
        child: Container(
          width: 150,
          height: 24,
          decoration: BoxDecoration(
            color: Colors.grey.shade200,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
      );
    }

    return Center(
      child: IntrinsicWidth(
        child: TextField(
          controller: _usernameController,
          textAlign: TextAlign.center,
          style: AppFonts.titleMedium(
            color: AppColors.text03,
            fontWeight: medium,
          ),
          decoration: InputDecoration(
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: AppColors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: AppColors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: AppColors.purple, width: 1.5),
            ),
            hintText: 'Agent name',
            hintStyle: AppFonts.titleMedium(color: AppColors.text02),
          ),
          onChanged: (value) {
            context.read<AgentCreationCubit>().updatePersonaUsername(value);
          },
        ),
      ),
    );
  }

  Widget _buildDescriptionField(AgentCreationState state) {
    if (state.isPersonaLoading) {
      return Container(
        width: double.infinity,
        height: 100,
        decoration: BoxDecoration(
          color: Colors.grey.shade200,
          borderRadius: BorderRadius.circular(12),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'About',
            style: AppFonts.bodySmall(color: AppColors.text02, fontWeight: medium),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _descriptionController,
            maxLines: 4,
            style: AppFonts.bodyMedium(color: AppColors.text),
            decoration: InputDecoration(
              isDense: true,
              contentPadding: EdgeInsets.zero,
              border: InputBorder.none,
              hintText: 'Describe your agent\'s personality...',
              hintStyle: AppFonts.bodyMedium(color: AppColors.text02),
            ),
            onChanged: (value) {
              context.read<AgentCreationCubit>().updatePersonaDescription(value);
            },
          ),
        ],
      ),
    );
  }

  String _getInitials(String name) {
    if (name.isEmpty) return '?';
    final words = name.trim().split(RegExp(r'\s+'));
    if (words.length >= 2) {
      return '${words[0][0]}${words[1][0]}'.toUpperCase();
    }
    return name.substring(0, name.length >= 2 ? 2 : 1).toUpperCase();
  }
}
