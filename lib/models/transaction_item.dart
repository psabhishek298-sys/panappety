import 'package:isar/isar.dart';

part 'transaction_item.g.dart';

@collection
class TransactionItem {
  Id id = Isar.autoIncrement;

  late double amount;
  
  late bool isIncome;
  
  late String category;
  
  // Optional link to a specific project
  int? projectId;
  
  late DateTime date;
  
  String? note;
  
  late DateTime createdAt;
}
