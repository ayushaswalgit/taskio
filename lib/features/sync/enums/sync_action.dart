import 'package:hive/hive.dart';

part 'sync_action.g.dart';

@HiveType(typeId: 4)
enum SyncAction {
  @HiveField(0)
  none,

  @HiveField(1)
  create,

  @HiveField(2)
  update,

  @HiveField(3)
  delete,
}
