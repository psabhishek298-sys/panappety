import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import '../../../models/project.dart';
import '../../../models/transaction.dart';

class IsarService {
  late Isar isar;

  Future<void> init() async {
    final dir = await getApplicationDocumentsDirectory();
    isar = await Isar.open(
      [ProjectSchema, TransactionSchema],
      directory: dir.path,
    );
  }

  // Add CRUD methods here
}
