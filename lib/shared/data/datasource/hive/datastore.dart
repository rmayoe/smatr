import 'package:hive_flutter/hive_flutter.dart';
import 'package:practae/shared/domain/entities/local/agent_local_entity.dart';
import 'package:practae/shared/domain/entities/local/ai_summary_local_entity.dart';
import 'package:practae/shared/domain/entities/local/chat_history_local_entity.dart';
import 'package:practae/shared/domain/entities/local/content_local_entity.dart';
import 'package:practae/shared/domain/entities/local/display_time_local_entity.dart';
import 'package:practae/shared/domain/entities/local/personalize_data_local_entity.dart';
import 'package:practae/shared/domain/entities/local/post_comment_local_entity.dart';
import 'package:practae/shared/domain/entities/local/post_content_local_entity.dart';
import 'package:practae/shared/domain/entities/local/post_local_entity.dart';
import 'package:practae/shared/domain/entities/local/practae_local_entity.dart';
import 'package:practae/shared/domain/entities/local/roadmap_local_entity.dart';
import 'package:practae/shared/domain/entities/local/schedule_config_local_entity.dart';
import 'package:practae/shared/domain/entities/local/section_local_entity.dart';
import 'package:practae/shared/domain/entities/local/section_roadmap_local_entity.dart';
import 'package:practae/shared/domain/entities/local/suggested_question_local_entity.dart';
import 'package:practae/shared/domain/entities/local/suggested_topic_local_entity.dart';

enum DatastoreDataString { practae, agent, posts }

class Datastore {
  static Future<void> initStorage() async {
    await Hive.initFlutter();

    // Register Practae-related adapters
    if (!Hive.isAdapterRegistered(10)) {
      Hive.registerAdapter(PractaeLocalEntityAdapter());
    }
    if (!Hive.isAdapterRegistered(11)) {
      Hive.registerAdapter(ContentLocalEntityAdapter());
    }
    if (!Hive.isAdapterRegistered(12)) {
      Hive.registerAdapter(SectionLocalEntityAdapter());
    }

    // Register adapters for legacy support (can be removed if no migration needed)
    if (!Hive.isAdapterRegistered(27)) {
      Hive.registerAdapter(ChatHistoryLocalEntityAdapter());
    }
    if (!Hive.isAdapterRegistered(22)) {
      Hive.registerAdapter(AISummaryLocalEntityAdapter());
    }
    if (!Hive.isAdapterRegistered(26)) {
      Hive.registerAdapter(ScheduleConfigLocalEntityAdapter());
    }
    if (!Hive.isAdapterRegistered(23)) {
      Hive.registerAdapter(DisplayTimeLocalEntityAdapter());
    }
    if (!Hive.isAdapterRegistered(24)) {
      Hive.registerAdapter(SectionRoadmapLocalEntityAdapter());
    }
    if (!Hive.isAdapterRegistered(25)) {
      Hive.registerAdapter(RoadmapLocalEntityAdapter());
    }

    // Register Agent-related adapters
    if (!Hive.isAdapterRegistered(21)) {
      Hive.registerAdapter(AgentLocalEntityAdapter());
    }
    if (!Hive.isAdapterRegistered(28)) {
      Hive.registerAdapter(PersonalizeDataLocalEntityAdapter());
    }

    // Register Post-related adapters (for social feed)
    if (!Hive.isAdapterRegistered(30)) {
      Hive.registerAdapter(PostContentLocalEntityAdapter());
    }
    if (!Hive.isAdapterRegistered(31)) {
      Hive.registerAdapter(PostLocalEntityAdapter());
    }
    if (!Hive.isAdapterRegistered(32)) {
      Hive.registerAdapter(PostCommentLocalEntityAdapter());
    }

    // Register Suggested Topics related adapters
    if (!Hive.isAdapterRegistered(33)) {
      Hive.registerAdapter(SuggestedQuestionLocalEntityAdapter());
    }
    if (!Hive.isAdapterRegistered(34)) {
      Hive.registerAdapter(SuggestedTopicLocalEntityAdapter());
    }
  }

  Future<DatastoreBox<E>> openBox<E>(String boxName) async {
    if (Hive.isBoxOpen(boxName)) {
      return box(boxName);
    }
    return DatastoreBox(boxName, await Hive.openBox<E>(boxName));
  }

  DatastoreBox<E> box<E>(String boxName) {
    final hiveBox = Hive.box<E>(boxName);
    return DatastoreBox(boxName, hiveBox);
  }

  Future<void> closeBox(String boxName) async {
    await Hive.box(boxName).close();
  }

  Future<void> deleteBox(String boxName) async {
    await Hive.deleteBoxFromDisk(boxName);
  }

  Future<void> deleteAllBoxes() async {
    await Hive.deleteFromDisk();
  }
}

class DatastoreBox<E> {
  final String name;
  final Box<E> box;

  DatastoreBox(this.name, this.box);

  Future<void> create(String key, E value) async {
    await box.put(key, value);
  }

  Future<void> update(String key, E value) async {
    await box.put(key, value);
  }

  Future<void> delete(String key) async {
    await box.delete(key);
  }

  E? get(dynamic key, {E? defaultValue}) {
    return box.get(key, defaultValue: defaultValue);
  }

  List<E> getAll() {
    return box.values.toList();
  }
}
