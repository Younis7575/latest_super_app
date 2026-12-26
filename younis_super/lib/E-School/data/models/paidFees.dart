import 'package:fuodz/utils/safe.dart';
import 'package:fuodz/E-School/data/models/sessionYear.dart';
import 'package:fuodz/E-School/data/models/studentClass.dart';

class PaidFees {
  late final int id;
  late final int parentId;
  late final int studentId;
  late final int classId;
  late final int mode;
  late final String transactionId;
  late final String chequeNumber;
  late final double totalAmount;
  late final DateTime dateOfPayment;
  late final int sessionYearId;
  late final SessionYear sessionYear;
  late final StudentClass stClass;
  late final bool isFullyPaid;

  PaidFees({
    required this.id,
    required this.parentId,
    required this.studentId,
    required this.classId,
    required this.mode,
    required this.transactionId,
    required this.chequeNumber,
    required this.totalAmount,
    required this.dateOfPayment,
    required this.sessionYearId,
    required this.sessionYear,
    required this.stClass,
    this.isFullyPaid = false,
  });

  PaidFees.fromJson(Map<String, dynamic> json) {
    id = Safe.integer(json["id"] ?? 0);
    parentId = Safe.integer(json["parent_id"] ?? 0);
    studentId = Safe.integer(json["student_id"] ?? 0);
    classId = Safe.integer(json["class_id"] ?? 0);
    mode = Safe.integer(json["mode"] ?? 0);
    isFullyPaid = json['is_fully_paid'].toString() == "1";
    transactionId = Safe.str(json["transaction_id"] ?? '');
    chequeNumber = Safe.str(json["cheque_no"] ?? '');
    totalAmount = Safe.dbl(json["total_amount"].toString());
    dateOfPayment = json['date'] == null
        ? DateTime.now()
        : DateTime.parse(json['date'].toString());
    sessionYearId = Safe.integer(json["session_year_id"] ?? 0);
    sessionYear = SessionYear.fromJson(Safe.map(json['session_year'] ?? {}));
    stClass = StudentClass.fromJson(Safe.map(json["class"] ?? {}));
  }
}
