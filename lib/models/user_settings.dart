import 'package:isar/isar.dart';

part 'user_settings.g.dart';

@collection
class UserSettings {
  Id id = Isar.autoIncrement;

  String? userName;
  
  List<String> incomeCategories = [
    'Project Payment',
    'Advance Payment',
    'Milestone Payment',
    'Consulting',
    'Other Income'
  ];
  
  List<String> expenseCategories = [
    'Hosting',
    'Domain',
    'Ads',
    'Internet',
    'Software',
    'Tools',
    'Laptop',
    'Office',
    'Personal',
    'Other'
  ];
}
