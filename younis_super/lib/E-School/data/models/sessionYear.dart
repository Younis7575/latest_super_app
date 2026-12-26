import 'package:fuodz/utils/safe.dart';
class SessionYear {
  SessionYear({
    required this.id,
    required this.name,
    required this.defaultValue,
    required this.startDate,
    required this.endDate,
    required this.feesDueCharges,
    required this.feesDueDate,
  });
  
  late final int id;
  late final String name;
  late final int defaultValue;
  late final DateTime startDate;
  late final DateTime endDate;
  late final String feesDueCharges;
  late final DateTime? feesDueDate;

  // Existing fromJson constructor
  SessionYear.fromJson(Map<String, dynamic> json) {
    id = Safe.integer(json['id'] ?? 0);
    name = Safe.str(json['name'] ?? "");
    defaultValue = Safe.integer(json['default'] ?? -1);
    startDate = json['start_date'] == null
        ? DateTime.now()
        : DateTime.parse(json['start_date'].toString());
    endDate = json['end_date'] == null
        ? DateTime.now()
        : DateTime.parse(json['end_date'].toString());
    feesDueCharges = json['fee_due_charges'].toString();
    feesDueDate = DateTime.tryParse(json['fee_due_date'].toString());
  }

  // Add this named constructor for default values
  SessionYear.empty() {
    id = 0;
    name = '';
    defaultValue = 0;
    startDate = DateTime.now();
    endDate = DateTime.now();
    feesDueCharges = '';
    feesDueDate = null;
  }
}
