import 'package:practae/shared/ai/services/practae_content_service.dart';
import 'package:practae/shared/data/repositories/agent_repository.dart';
import 'package:practae/shared/data/repositories/practae_repository.dart';
import 'package:practae/shared/domain/enums/practae_progress.dart';
import 'package:practae/shared/domain/models/agent_model.dart';
import 'package:practae/shared/domain/models/content_data.dart';
import 'package:practae/shared/domain/models/practae_model.dart';
import 'package:practae/shared/utils/logg.dart';
import 'package:uuid/uuid.dart';

const _log = AppLog('PractaeGenerationService');

/// Service responsible for pre-generating practae items based on Agent preferences.
/// Uses a preload approach: each Agent always has exactly one upcoming practae pre-generated.
class PractaeGenerationService {
  final IPractaeRepository _practaeRepo;
  final IAgentRepository _agentRepo;
  final IPractaeContentService _contentService;
  bool _generatingInProgress = false;

  PractaeGenerationService(this._practaeRepo, this._agentRepo, this._contentService);

  Future<void> ensureAllAgentsHaveUpcomingPractae() async {
    if (_generatingInProgress) return;
    _generatingInProgress = true;

    final allAgents = _agentRepo.getAll();
    print('#--> all agents ${allAgents.length}');

    for (final agent in allAgents) {
      if (!agent.isRetired) {
        await ensureAgentHasUpcomingPractae(agent.id);
      }
    }
    _generatingInProgress = false;
  }

  /// Ensure a specific agent has an upcoming practae pre-generated.
  /// If any incomplete practae exists (past or future), does nothing.
  /// Only generates new practae when all previous ones are completed.
  Future<void> ensureAgentHasUpcomingPractae(String agentId) async {
    final agent = await _agentRepo.get(agentId);
    if (agent == null) return;

    // Check for ANY incomplete practae (regardless of date - past or future)
    final existingIncomplete = _practaeRepo.getIncompletePractaeForAgent(agentId);

    if (existingIncomplete != null) {
      // Incomplete practae exists (could be past or future), don't generate new one
      // User must complete the existing one first
      _log.debug(
        'ensureAgentHasUpcomingPractae',
        'Agent $agentId has incomplete practae ${existingIncomplete.id}, skipping generation',
      );
      return;
    }

    // No incomplete practae exists, generate new one for this agent
    await _generatePractaeForAgent(agent);
  }

  /// Called when a practae is marked as completed for an agent.
  /// Generates the next practae.
  Future<void> onPractaeCompleted(PractaeModel completedPractae) async {
    if (completedPractae.agentId == null) return;

    // Generate next practae for this agent
    await ensureAgentHasUpcomingPractae(completedPractae.agentId!);
  }

  /// Called when an agent is deleted.
  /// Removes all associated practae.
  Future<void> onAgentDeleted(String agentId) async {
    await _practaeRepo.deleteAllForAgent(agentId);
  }

  /// Generate a new practae for a specific agent using AI content generation
  Future<void> _generatePractaeForAgent(AgentModel agent) async {
    try {
      _log.debug('_generatePractaeForAgent', 'Generating AI content for agent: ${agent.title}');

      // Generate content using AI with agent preferences
      final contentResult = await _contentService.generateAgentContent(
        agentTitle: agent.title,
        agentSummary: agent.summary.summary,
        preferredContent: agent.preferredContent,
        personalization: agent.personalization,
      );

      final practae = PractaeModel(
        id: const Uuid().v4(),
        agentTitle: agent.title,
        title: contentResult.title,
        toLearn: contentResult.toLearn,
        content: contentResult.content,
        duration: contentResult.duration,
        date: DateTime.now(),
        progress: PractaeProgress.notStarted,
        agentId: agent.id,
      );

      await _practaeRepo.create(practae);
      _log.debug('_generatePractaeForAgent', 'Created practae: ${practae.title}');
    } catch (e) {
      _log.error('_generatePractaeForAgent', 'AI generation failed: $e');
      await _generateFallbackAgentPractae(agent);
    }
  }

  /// Generate fallback practae content for agent when AI fails
  Future<void> _generateFallbackAgentPractae(AgentModel agent) async {
    final content = ArticleContentData(
      id: const Uuid().v4(),
      title: agent.title,
      body:
          'Content for ${agent.title} will be available soon. Review your learning preferences and try again later.',
    );

    final practae = PractaeModel(
      id: const Uuid().v4(),
      agentTitle: agent.title,
      title: agent.title,
      toLearn: 'Continue learning about ${agent.title}',
      content: content,
      duration: const Duration(minutes: 15),
      date: DateTime.now(),
      progress: PractaeProgress.notStarted,
      agentId: agent.id,
    );

    await _practaeRepo.create(practae);
  }
}
