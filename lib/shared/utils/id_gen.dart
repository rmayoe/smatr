import 'package:uuid/uuid.dart';

class IdGen {
  static int generateIdInt() => DateTime.now().microsecondsSinceEpoch;
  static String getId() => const Uuid().v1();
}
