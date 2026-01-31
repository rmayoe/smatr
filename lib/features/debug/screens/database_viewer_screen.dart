import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:practae/shared/data/datasource/hive/datastore.dart';
import 'package:practae/shared/domain/entities/local/ai_summary_local_entity.dart';
import 'package:practae/shared/domain/entities/local/chat_history_local_entity.dart';
import 'package:practae/shared/domain/entities/local/content_local_entity.dart';
import 'package:practae/shared/domain/entities/local/display_time_local_entity.dart';
import 'package:practae/shared/domain/entities/local/learn_plan_local_entity.dart';
import 'package:practae/shared/domain/entities/local/practae_local_entity.dart';
import 'package:practae/shared/domain/entities/local/roadmap_local_entity.dart';
import 'package:practae/shared/domain/entities/local/section_local_entity.dart';
import 'package:practae/shared/domain/entities/local/section_roadmap_local_entity.dart';
import 'package:practae/shared/domain/entities/local/schedule_config_local_entity.dart';
import 'package:practae/shared/domain/models/schedule_config.dart';
import 'package:practae/shared/utils/app_colors.dart';

class DatabaseViewerScreen extends StatefulWidget {
  const DatabaseViewerScreen({super.key});

  @override
  State<DatabaseViewerScreen> createState() => _DatabaseViewerScreenState();
}

class _DatabaseViewerScreenState extends State<DatabaseViewerScreen> {
  final List<String> _boxNames = [
    DatastoreDataString.practae.name,
    DatastoreDataString.learnPlan.name,
  ];

  Map<String, List<MapEntry<dynamic, dynamic>>> _boxData = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadBoxData();
  }

  Future<void> _loadBoxData() async {
    final Map<String, List<MapEntry<dynamic, dynamic>>> data = {};

    // Load practae box with correct type
    try {
      final practaeBoxName = DatastoreDataString.practae.name;
      Box<PractaeLocalEntity> practaeBox;
      if (Hive.isBoxOpen(practaeBoxName)) {
        practaeBox = Hive.box<PractaeLocalEntity>(practaeBoxName);
      } else {
        practaeBox = await Hive.openBox<PractaeLocalEntity>(practaeBoxName);
      }
      data[practaeBoxName] = practaeBox.toMap().entries.toList();
    } catch (e) {
      data[DatastoreDataString.practae.name] = [];
    }

    // Load learnPlan box with correct type
    try {
      final learnPlanBoxName = DatastoreDataString.learnPlan.name;
      Box<LearnPlanLocalEntity> learnPlanBox;
      if (Hive.isBoxOpen(learnPlanBoxName)) {
        learnPlanBox = Hive.box<LearnPlanLocalEntity>(learnPlanBoxName);
      } else {
        learnPlanBox = await Hive.openBox<LearnPlanLocalEntity>(learnPlanBoxName);
      }
      data[learnPlanBoxName] = learnPlanBox.toMap().entries.toList();
    } catch (e) {
      data[DatastoreDataString.learnPlan.name] = [];
    }

    setState(() {
      _boxData = data;
      _isLoading = false;
    });
  }

  Future<void> _deleteEntry(String boxName, dynamic key) async {
    try {
      if (boxName == DatastoreDataString.practae.name) {
        final box = Hive.box<PractaeLocalEntity>(boxName);
        await box.delete(key);
      } else if (boxName == DatastoreDataString.learnPlan.name) {
        final box = Hive.box<LearnPlanLocalEntity>(boxName);
        await box.delete(key);
      }
      _loadBoxData();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to delete: $e'), backgroundColor: AppColors.coral),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        title: const Text(
          'Database Viewer',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.white),
        ),
        backgroundColor: AppColors.darkGray6,
        iconTheme: const IconThemeData(color: AppColors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () {
              setState(() => _isLoading = true);
              _loadBoxData();
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.coral))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _boxNames.length,
              itemBuilder: (context, index) {
                final boxName = _boxNames[index];
                final entries = _boxData[boxName] ?? [];
                return _BoxCard(
                  boxName: boxName,
                  entries: entries,
                  onDeleteEntry: (key) => _deleteEntry(boxName, key),
                );
              },
            ),
    );
  }
}

class _BoxCard extends StatefulWidget {
  final String boxName;
  final List<MapEntry<dynamic, dynamic>> entries;
  final void Function(dynamic key) onDeleteEntry;

  const _BoxCard({required this.boxName, required this.entries, required this.onDeleteEntry});

  @override
  State<_BoxCard> createState() => _BoxCardState();
}

class _BoxCardState extends State<_BoxCard> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: () => setState(() => _isExpanded = !_isExpanded),
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.coral.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.storage_rounded, color: AppColors.coral, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.boxName,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: AppColors.text,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${widget.entries.length} entries',
                          style: TextStyle(fontSize: 12, color: AppColors.text.withOpacity(0.6)),
                        ),
                      ],
                    ),
                  ),
                  Icon(_isExpanded ? Icons.expand_less : Icons.expand_more, color: AppColors.gray2),
                ],
              ),
            ),
          ),
          if (_isExpanded) ...[
            const Divider(height: 1),
            if (widget.entries.isEmpty)
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'No entries',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.gray2,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.all(12),
                itemCount: widget.entries.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final entry = widget.entries[index];
                  return _EntryTile(
                    entryKey: entry.key,
                    entryValue: entry.value,
                    onDelete: () => widget.onDeleteEntry(entry.key),
                  );
                },
              ),
          ],
        ],
      ),
    );
  }
}

class _EntryTile extends StatefulWidget {
  final dynamic entryKey;
  final dynamic entryValue;
  final VoidCallback onDelete;

  const _EntryTile({required this.entryKey, required this.entryValue, required this.onDelete});

  @override
  State<_EntryTile> createState() => _EntryTileState();
}

class _EntryTileState extends State<_EntryTile> {
  bool _isValueExpanded = false;

  void _showDeleteConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Entry'),
        content: Text('Are you sure you want to delete entry "${widget.entryKey}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              widget.onDelete();
            },
            style: TextButton.styleFrom(foregroundColor: AppColors.coral),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  String _formatValue(dynamic value) {
    try {
      if (value == null) return 'null';

      // Try to convert to JSON for pretty printing
      final jsonString = const JsonEncoder.withIndent('  ').convert(_toJson(value));
      return jsonString;
    } catch (e) {
      return value.toString();
    }
  }

  dynamic _toJson(dynamic value) {
    if (value == null) return null;
    if (value is String) return value;
    if (value is num || value is bool) return value;
    if (value is DateTime) return value.toIso8601String();
    if (value is List) return value.map(_toJson).toList();
    if (value is Map) {
      return value.map((k, v) => MapEntry(k.toString(), _toJson(v)));
    }

    // Handle specific entity types
    if (value is LearnPlanLocalEntity) {
      return {
        '_type': 'LearnPlanLocalEntity',
        'id': value.id,
        'title': value.title,
        'chats': _toJson(value.chats),
        'summary': _toJson(value.summary),
        'displayTime': _toJson(value.displayTime),
        'viewSummary': value.viewSummary,
        'roadmap': _toJson(value.roadmap),
        'streakCount': value.streakCount,
        'completedRoadmapIds': value.completedRoadmapIds,
      };
    }

    if (value is PractaeLocalEntity) {
      return {
        '_type': 'PractaeLocalEntity',
        'id': value.id,
        'planTitle': value.planTitle,
        'title': value.title,
        'toLearn': value.toLearn,
        'content': _toJson(value.content),
        'durationMinutes': value.durationMinutes,
        'date': value.date.toIso8601String(),
        'progressIndex': value.progressIndex,
        'learnPlanId': value.learnPlanId,
        'roadmapId': value.roadmapId,
      };
    }

    if (value is ChatHistoryLocalEntity) {
      return {
        '_type': 'ChatHistoryLocalEntity',
        'id': value.id,
        'chatTypeIndex': value.chatTypeIndex,
        'message': value.message,
      };
    }

    if (value is AISummaryLocalEntity) {
      return {
        '_type': 'AISummaryLocalEntity',
        'summary': value.summary,
        'important': value.important,
      };
    }

    if (value is DisplayTimeLocalEntity) {
      return {
        '_type': 'DisplayTimeLocalEntity',
        'startDateTime': value.startDateTime.toIso8601String(),
        'schedule': _toJson(value.schedule),
        'endDate': value.endDate?.toIso8601String(),
      };
    }

    if (value is ScheduleConfigLocalEntity) {
      final model = value.toModel();
      return {
        '_type': 'ScheduleConfigLocalEntity',
        'type': model.type.name,
        'selectedDays': model.selectedDays.map((d) => d.name).toList(),
        'time': model.time != null
            ? {'hour': model.time!.hour, 'minute': model.time!.minute}
            : null,
        'customRRule': model.customRRule,
        'displayText': model.toDisplayText(),
      };
    }

    if (value is SectionRoadmapLocalEntity) {
      return {
        '_type': 'SectionRoadmapLocalEntity',
        'id': value.id,
        'title': value.title,
        'desc': value.desc,
        'roadmaps': _toJson(value.roadmaps),
      };
    }

    if (value is RoadmapLocalEntity) {
      return {
        '_type': 'RoadmapLocalEntity',
        'id': value.id,
        'title': value.title,
        'desc': value.desc,
      };
    }

    if (value is ContentLocalEntity) {
      return {
        '_type': 'ContentLocalEntity',
        'id': value.id,
        'contentTypeIndex': value.contentTypeIndex,
        'sections': _toJson(value.sections),
        'articleTitle': value.articleTitle,
        'articleBody': value.articleBody,
      };
    }

    if (value is SectionLocalEntity) {
      return {
        '_type': 'SectionLocalEntity',
        'id': value.id,
        'title': value.title,
        'description': value.description,
        'content': value.content,
      };
    }

    if (value is ScheduleConfig) {
      return {
        '_type': 'ScheduleConfig',
        'type': value.type.name,
        'selectedDays': value.selectedDays.map((d) => d.name).toList(),
        'time': value.time != null
            ? {'hour': value.time!.hour, 'minute': value.time!.minute}
            : null,
        'customRRule': value.customRRule,
        'rrule': value.toRRule(),
        'displayText': value.toDisplayText(),
      };
    }

    // Fallback for unknown types
    return value.toString();
  }

  @override
  Widget build(BuildContext context) {
    final formattedValue = _formatValue(widget.entryValue);
    final isLongValue = formattedValue.length > 100;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.lightGrey7,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.gray50.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.darkGray6,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    'Key: ${widget.entryKey}',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: AppColors.white,
                      fontFamily: 'monospace',
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              if (isLongValue)
                GestureDetector(
                  onTap: () => setState(() => _isValueExpanded = !_isValueExpanded),
                  child: Text(
                    _isValueExpanded ? 'Collapse' : 'Expand',
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.coral,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () => _showDeleteConfirmation(context),
                child: const Icon(Icons.delete_outline_rounded, size: 18, color: AppColors.coral),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              isLongValue && !_isValueExpanded
                  ? '${formattedValue.substring(0, 100)}...'
                  : formattedValue,
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.text,
                fontFamily: 'monospace',
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
