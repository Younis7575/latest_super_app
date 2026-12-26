import 'package:fuodz/utils/safe.dart';
class NewLatestTransactionModel {
  NewLatestTransactionModel({
    required this.data,
  });

  final List<Datum> data;

  factory NewLatestTransactionModel.fromJson(Map<String, dynamic> json) {
    return NewLatestTransactionModel(
      data: json["data"] == null
          ? []
          : List<Datum>.from(json["data"]!.map((x) => Datum.fromJson(Safe.map(x)))),
    );
  }
}

class Datum {
  Datum({
    required this.id,
    required this.senderId,
    required this.reciverId,
    required this.isCredit,
    required this.isDebit,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    required this.usersender,
    required this.usersreciver,
  });

  final int? id;
  final String? senderId;
  final String? reciverId;
  final String? isCredit;
  final String? isDebit;
  final String? status;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final List<Usersender> usersender;
  final List<Usersreciver> usersreciver;

  factory Datum.fromJson(Map<String, dynamic> json) {
    return Datum(
      id: json["id"],
      senderId: json["sender_id"]?.toString(),
      reciverId: json["reciver_id"]?.toString(),
      isCredit: json["is_credit"]?.toString(),
      isDebit: json["is_debit"]?.toString(),
      status: json["status"]?.toString(),
      createdAt: DateTime.tryParse(Safe.str(json["created_at"])),
      updatedAt: DateTime.tryParse(Safe.str(json["updated_at"])),
      usersender: json["usersender"] == null
          ? []
          : List<Usersender>.from(
              json["usersender"]!.map((x) => Usersender.fromJson(Safe.map(x)))),
      usersreciver: json["usersreciver"] == null
          ? []
          : List<Usersreciver>.from(
              json["usersreciver"]!.map((x) => Usersreciver.fromJson(Safe.map(x)))),
    );
  }

  // factory Datum.fromJson(Map<String, dynamic> json){
  //     return Datum(
  //         id: json["id"],
  //         senderId: json["sender_id"],
  //         reciverId: json["reciver_id"],
  //         isCredit: json["is_credit"],
  //         isDebit: json["is_debit"],
  //         status: json["status"],
  //         createdAt: DateTime.tryParse(json["created_at"] ?? ""),
  //         updatedAt: DateTime.tryParse(json["updated_at"] ?? ""),
  //         usersender: json["usersender"] == null ? [] : List<Usersender>.from(json["usersender"]!.map((x) => Usersender.fromJson(x))),
  //         usersreciver: json["usersreciver"] == null ? [] : List<Usersreciver>.from(json["usersreciver"]!.map((x) => Usersreciver.fromJson(x))),
  //     );
  // }
}

class Usersender {
  Usersender({
    required this.id,
    required this.code,
    required this.name,
    required this.email,
    required this.phone,
    required this.countryCode,
    required this.commission,
    required this.emailVerifiedAt,
    required this.vendorId,
    required this.isActive,
    required this.type,
    required this.isOnline,
    required this.creatorId,
    required this.language,
    required this.createdAt,
    required this.updatedAt,
    required this.deletedAt,
    required this.roleName,
    required this.roleId,
    required this.formattedDate,
    required this.photo,
    required this.rating,
    required this.assignedOrders,
    required this.rawPhone,
    required this.isTaxiDriver,
    required this.documentRequested,
    required this.pendingDocumentApproval,
    required this.roles,
    required this.media,
  });

  final int? id;
  final String? code;
  final String? name;
  final String? email;
  final String? phone;
  final String? countryCode;
  final int? commission;
  final dynamic emailVerifiedAt;
  final dynamic vendorId;
  final String? isActive;
  final String? type;
  final String? isOnline;
  final dynamic creatorId;
  final String? language;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final dynamic deletedAt;
  final String? roleName;
  final String? roleId;
  final String? formattedDate;
  final String? photo;
  final String? rating;
  final int? assignedOrders;
  final String? rawPhone;
  final bool? isTaxiDriver;
  final bool? documentRequested;
  final bool? pendingDocumentApproval;
  final List<dynamic> roles;
  final List<dynamic> media;

  factory Usersender.fromJson(Map<String, dynamic> json) {
    return Usersender(
      id: json["id"],
      code: json["code"].toString(),
      name: json["name"].toString(),
      email: json["email"].toString(),
      phone: json["phone"].toString(),
      countryCode: json["country_code"].toString(),
      commission: json["commission"],
      emailVerifiedAt: json["email_verified_at"],
      vendorId: json["vendor_id"],
      isActive: json["is_active"].toString(),
      type: json["type"].toString(),
      isOnline: json["is_online"].toString(),
      creatorId: json["creator_id"],
      language: json["language"].toString(),
      createdAt: DateTime.tryParse(Safe.str(json["created_at"])),
      updatedAt: DateTime.tryParse(Safe.str(json["updated_at"])),
      deletedAt: json["deleted_at"],
      roleName: json["role_name"].toString(),
      roleId: json["role_id"].toString(),
      formattedDate: json["formatted_date"].toString(),
      photo: json["photo"].toString(),
      rating: json["rating"].toString(),
      assignedOrders: json["assigned_orders"],
      rawPhone: json["raw_phone"].toString(),
      isTaxiDriver: json["is_taxi_driver"],
      documentRequested: json["document_requested"],
      pendingDocumentApproval: json["pending_document_approval"],
      roles: json["roles"] == null
          ? []
          : List<dynamic>.from(json["roles"]!.map((x) => x)),
      media: json["media"] == null
          ? []
          : List<dynamic>.from(json["media"]!.map((x) => x)),
    );
  }
}

class Usersreciver {
  Usersreciver({
    required this.id,
    required this.code,
    required this.name,
    required this.email,
    required this.phone,
    required this.countryCode,
    required this.commission,
    required this.emailVerifiedAt,
    required this.vendorId,
    required this.isActive,
    required this.type,
    required this.isOnline,
    required this.creatorId,
    required this.language,
    required this.createdAt,
    required this.updatedAt,
    required this.deletedAt,
    required this.roleName,
    required this.roleId,
    required this.formattedDate,
    required this.photo,
    required this.rating,
    required this.assignedOrders,
    required this.rawPhone,
    required this.isTaxiDriver,
    required this.documentRequested,
    required this.pendingDocumentApproval,
    required this.roles,
    required this.media,
  });

  final int? id;
  final String? code;
  final String? name;
  final String? email;
  final String? phone;
  final String? countryCode;
  final int? commission;
  final dynamic emailVerifiedAt;
  final dynamic vendorId;
  final String? isActive;
  final String? type;
  final String? isOnline;
  final dynamic creatorId;
  final String? language;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final dynamic deletedAt;
  final String? roleName;
  final dynamic? roleId;
  final String? formattedDate;
  final String? photo;
  final String? rating;
  final int? assignedOrders;
  final String? rawPhone;
  final bool? isTaxiDriver;
  final bool? documentRequested;
  final bool? pendingDocumentApproval;
  final List<Role> roles;
  final List<dynamic> media;

  factory Usersreciver.fromJson(Map<String, dynamic> json) {
    return Usersreciver(
      id: json["id"],
      code: json["code"].toString(),
      name: json["name"].toString(),
      email: json["email"].toString(),
      phone: json["phone"].toString(),
      countryCode: json["country_code"].toString(),
      commission: json["commission"],
      emailVerifiedAt: json["email_verified_at"],
      vendorId: json["vendor_id"],
      isActive: json["is_active"].toString(),
      type: json["type"].toString(),
      isOnline: json["is_online"].toString(),
      creatorId: json["creator_id"],
      language: json["language"],
      createdAt: DateTime.tryParse(Safe.str(json["created_at"])),
      updatedAt: DateTime.tryParse(Safe.str(json["updated_at"])),
      deletedAt: json["deleted_at"],
      roleName: json["role_name"].toString(),
      roleId: json["role_id"],
      formattedDate: json["formatted_date"].toString(),
      photo: json["photo"].toString(),
      rating: json["rating"].toString(),
      assignedOrders: json["assigned_orders"],
      rawPhone: json["raw_phone"].toString(),
      isTaxiDriver: json["is_taxi_driver"],
      documentRequested: json["document_requested"],
      pendingDocumentApproval: json["pending_document_approval"],
      roles: json["roles"] == null
          ? []
          : List<Role>.from(json["roles"]!.map((x) => Role.fromJson(Safe.map(x)))),
      media: json["media"] == null
          ? []
          : List<dynamic>.from(json["media"]!.map((x) => x)),
    );
  }
}

class Role {
  Role({
    required this.id,
    required this.name,
    required this.guardName,
    required this.createdAt,
    required this.updatedAt,
    required this.pivot,
  });

  final int? id;
  final String? name;
  final String? guardName;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final Pivot? pivot;

  factory Role.fromJson(Map<String, dynamic> json) {
    return Role(
      id: json["id"],
      name: json["name"],
      guardName: json["guard_name"],
      createdAt: DateTime.tryParse(Safe.str(json["created_at"] ?? "")),
      updatedAt: DateTime.tryParse(Safe.str(json["updated_at"] ?? "")),
      pivot: json["pivot"] == null ? null : Pivot.fromJson(json["pivot"]),
    );
  }
}

class Pivot {
  Pivot({
    required this.modelId,
    required this.roleId,
    required this.modelType,
  });

  final String? modelId;
  final String? roleId;
  final String? modelType;

  factory Pivot.fromJson(Map<String, dynamic> json) {
    return Pivot(
      modelId: json["model_id"].toString(),
      roleId: json["role_id"].toString(),
      modelType: json["model_type"].toString(),
    );
  }
}
