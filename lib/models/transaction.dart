import 'package:isar/isar.dart';

part 'transaction.g.dart';

@collection
class Transaction {
  Id id = Isar.autoIncrement;

  double amount = 0;
  
  @Enumerated(EnumType.name)
  late TransactionType type;
  
  String? category;
  late DateTime date;
  String? notes;
  
  int? projectId; // Reference to Project ID
}

enum TransactionType {
  income,
  expense
}
