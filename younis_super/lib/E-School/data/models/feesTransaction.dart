import 'package:fuodz/utils/safe.dart';
import 'package:fuodz/E-School/data/models/sessionYear.dart';
import 'package:fuodz/E-School/utils/labelKeys.dart';
import 'package:fuodz/E-School/utils/uiUtils.dart';

class FeesTransaction {
  int id;
  int studentId;
  String studentFirstName;
  String studentLastName;
  int classId;
  int parentId;
  int mode;
  int typeOfFee;
  int paymentGateway;
  String? chequeNo;
  String? orderId;
  String? paymentId;
  String? paymentSignature;
  DateTime? date;
  int paymentStatus;
  double totalAmount;
  SessionYear sessionYear;

  String get modeImagePath {
    switch (mode) {
      case 1:
        return UiUtils.getImagePath("cheque_payment_icon.svg");
      case 2:
        return UiUtils.getImagePath("online_payment_icon.svg");
      default:
        return UiUtils.getImagePath("cash_payment_icon.svg");
    }
  }

  String get fullName => "$studentFirstName $studentLastName";

  String get feeTypeKey {
    switch (typeOfFee) {
      case 1:
        return instalmentKey;
      case 2:
        return optionalTitleKey;
      default:
        return compulsoryTitleKey;
    }
  }

  String get modeKey {
    switch (mode) {
      case 1:
        return chequeKey;
      case 2:
        return onlineKey;
      default:
        return cashKey;
    }
  }

  String get paymentGatewayString {
    switch (paymentGateway) {
      case 2:
        return "Stripe";
      default:
        return "Razorpay";
    }
  }

  String get paymentStatusKey {
    switch (paymentStatus) {
      case 1:
        return successKey;
      case 2:
        return pendingKey;
      default:
        return failedKey;
    }
  }

  FeesTransaction({
    required this.id,
    required this.studentId,
    required this.classId,
    required this.parentId,
    required this.mode,
    required this.typeOfFee,
    required this.paymentGateway,
    required this.studentFirstName,
    required this.studentLastName,
    this.orderId,
    this.paymentId,
    this.paymentSignature,
    this.chequeNo,
    this.date,
    required this.paymentStatus,
    required this.totalAmount,
    required this.sessionYear,
  });

  factory FeesTransaction.fromJson(Map<String, dynamic> map) {
    return FeesTransaction(
      id: Safe.integer(map['id']),
      studentId: Safe.integer(map['student_id']),
      studentFirstName: Safe.str(map['student']?['user']?['first_name']),
      studentLastName: Safe.str(map['student']?['user']?['last_name']),
      date: DateTime.tryParse(map['date'].toString()),
      classId: Safe.integer(map['class_id']),
      parentId: Safe.integer(map['parent_id']),
      chequeNo: map['cheque_no'],
      mode: Safe.integer(map['mode']),
      typeOfFee: Safe.integer(map['type_of_fee']),
      paymentGateway: Safe.integer(map['payment_gateway'] ?? 0),
      orderId: map['order_id'],
      paymentId: map['payment_id'],
      paymentSignature: map['payment_signature'],
      paymentStatus: Safe.integer(map['payment_status']),
      totalAmount: Safe.dbl(map['total_amount'].toString()),
      sessionYear:
          SessionYear.fromJson(Safe.map(map['session_year'])),
    );
  }
}
