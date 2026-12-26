import 'package:fuodz/utils/safe.dart';
class MyBetModel {
  String? pageTitle;
  List<Logs>? logs;
  bool? success;

  MyBetModel({this.pageTitle, this.logs, this.success});

  MyBetModel.fromJson(Map<String, dynamic> json) {
    pageTitle = json['page_title'];
    if (json['logs'] != null) {
      logs = <Logs>[];
      json['logs'].forEach((v) {
        logs!.add(new Logs.fromJson(Safe.map(v)));
      });
    }
    success = json['success'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['page_title'] = this.pageTitle;
    if (this.logs != null) {
      data['logs'] = this.logs!.map((v) => v.toJson()).toList();
    }
    data['success'] = this.success;
    return data;
  }
}

class Logs {
  int? id;
  int? userId;
  int? matchId;
  int? betquestionId;
  int? betoptionId;
  String? investAmount;
  String? returnAmount;
  String? charge;
  String? remainingBalance;
  String? ratio;
  int? status;
  String? createdAt;
  String? updatedAt;
  String? imageUrlTeam1;
  String? imageUrlTeam2;
  User? user;
  Match? match;
  Ques? ques;
  Betoption? betoption;

  Logs(
      {this.id,
      this.userId,
      this.matchId,
      this.betquestionId,
      this.betoptionId,
      this.investAmount,
      this.returnAmount,
      this.charge,
      this.remainingBalance,
      this.ratio,
      this.status,
      this.createdAt,
      this.updatedAt,
      this.imageUrlTeam1,
      this.imageUrlTeam2,
      this.user,
      this.match,
      this.ques,
      this.betoption});

  Logs.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    userId = json['user_id'];
    matchId = json['match_id'];
    betquestionId = json['betquestion_id'];
    betoptionId = json['betoption_id'];
    investAmount = json['invest_amount'];
    returnAmount = json['return_amount'];
    charge = json['charge'];
    remainingBalance = json['remaining_balance'];
    ratio = json['ratio'];
    status = json['status'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    imageUrlTeam1 = json['image_url_team_1'];
    imageUrlTeam2 = json['image_url_team_2'];
    user = json['user'] != null ? new User.fromJson(json['user']) : null;
    match = json['match'] != null ? new Match.fromJson(json['match']) : null;
    ques = json['ques'] != null ? new Ques.fromJson(json['ques']) : null;
    betoption = json['betoption'] != null
        ? new Betoption.fromJson(json['betoption'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['user_id'] = this.userId;
    data['match_id'] = this.matchId;
    data['betquestion_id'] = this.betquestionId;
    data['betoption_id'] = this.betoptionId;
    data['invest_amount'] = this.investAmount;
    data['return_amount'] = this.returnAmount;
    data['charge'] = this.charge;
    data['remaining_balance'] = this.remainingBalance;
    data['ratio'] = this.ratio;
    data['status'] = this.status;
    data['created_at'] = this.createdAt;
    data['updated_at'] = this.updatedAt;
    data['image_url_team_1'] = this.imageUrlTeam1;
    data['image_url_team_2'] = this.imageUrlTeam2;
    if (this.user != null) {
      data['user'] = this.user!.toJson();
    }
    if (this.match != null) {
      data['match'] = this.match!.toJson();
    }
    if (this.ques != null) {
      data['ques'] = this.ques!.toJson();
    }
    if (this.betoption != null) {
      data['betoption'] = this.betoption!.toJson();
    }
    return data;
  }
}

class User {
  int? id;
  String? code;
  String? name;
  String? email;
  String? phone;
  String? countryCode;
  int? commission;
  Null? emailVerifiedAt;
  Null? vendorId;
  int? isActive;
  String? type;
  int? isOnline;
  int? isBlock;
  int? following;
  int? followers;
  int? isInvitedToRoom;
  Null? creatorId;
  String? language;
  Null? image;
  String? createdAt;
  String? updatedAt;
  Null? deletedAt;
  String? roleName;
  int? roleId;
  String? formattedDate;
  String? photo;
  String? rating;
  int? assignedOrders;
  String? rawPhone;
  bool? isTaxiDriver;
  bool? documentRequested;
  bool? pendingDocumentApproval;
  List<Roles>? roles;
  List<Null>? media;

  User(
      {this.id,
      this.code,
      this.name,
      this.email,
      this.phone,
      this.countryCode,
      this.commission,
      this.emailVerifiedAt,
      this.vendorId,
      this.isActive,
      this.type,
      this.isOnline,
      this.isBlock,
      this.following,
      this.followers,
      this.isInvitedToRoom,
      this.creatorId,
      this.language,
      this.image,
      this.createdAt,
      this.updatedAt,
      this.deletedAt,
      this.roleName,
      this.roleId,
      this.formattedDate,
      this.photo,
      this.rating,
      this.assignedOrders,
      this.rawPhone,
      this.isTaxiDriver,
      this.documentRequested,
      this.pendingDocumentApproval,
      this.roles,
      this.media});

  User.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    code = json['code'];
    name = json['name'];
    email = json['email'];
    phone = json['phone'];
    countryCode = json['country_code'];
    commission = json['commission'];
    emailVerifiedAt = json['email_verified_at'];
    vendorId = json['vendor_id'];
    isActive = json['is_active'];
    type = json['type'];
    isOnline = json['is_online'];
    isBlock = json['is_block'];
    following = json['following'];
    followers = json['followers'];
    isInvitedToRoom = json['is_invited_to_room'];
    creatorId = json['creator_id'];
    language = json['language'];
    image = json['image'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    deletedAt = json['deleted_at'];
    roleName = json['role_name'];
    roleId = json['role_id'];
    formattedDate = json['formatted_date'];
    photo = json['photo'];
    rating = json['rating'];
    assignedOrders = json['assigned_orders'];
    rawPhone = json['raw_phone'];
    isTaxiDriver = json['is_taxi_driver'];
    documentRequested = json['document_requested'];
    pendingDocumentApproval = json['pending_document_approval'];
    // if (json['roles'] != null) {
    //   roles = <Roles>[];
    //   json['roles'].forEach((v) {
    //     roles!.add(new Roles.fromJson(v));
    //   });
    // }
    // if (json['media'] != null) {
    //   media = <Null>[];
    //   json['media'].forEach((v) {
    //     media!.add(new Null.fromJson(v));
    //   });
    // }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['code'] = this.code;
    data['name'] = this.name;
    data['email'] = this.email;
    data['phone'] = this.phone;
    data['country_code'] = this.countryCode;
    data['commission'] = this.commission;
    data['email_verified_at'] = this.emailVerifiedAt;
    data['vendor_id'] = this.vendorId;
    data['is_active'] = this.isActive;
    data['type'] = this.type;
    data['is_online'] = this.isOnline;
    data['is_block'] = this.isBlock;
    data['following'] = this.following;
    data['followers'] = this.followers;
    data['is_invited_to_room'] = this.isInvitedToRoom;
    data['creator_id'] = this.creatorId;
    data['language'] = this.language;
    data['image'] = this.image;
    data['created_at'] = this.createdAt;
    data['updated_at'] = this.updatedAt;
    data['deleted_at'] = this.deletedAt;
    data['role_name'] = this.roleName;
    data['role_id'] = this.roleId;
    data['formatted_date'] = this.formattedDate;
    data['photo'] = this.photo;
    data['rating'] = this.rating;
    data['assigned_orders'] = this.assignedOrders;
    data['raw_phone'] = this.rawPhone;
    data['is_taxi_driver'] = this.isTaxiDriver;
    data['document_requested'] = this.documentRequested;
    data['pending_document_approval'] = this.pendingDocumentApproval;
    if (this.roles != null) {
      data['roles'] = this.roles!.map((v) => v.toJson()).toList();
    }
    // if (this.media != null) {
    //   data['media'] = this.media!.map((v) => v.toJson()).toList();
    // }
    return data;
  }
}

class Roles {
  int? id;
  String? name;
  String? guardName;
  String? createdAt;
  String? updatedAt;
  Pivot? pivot;

  Roles(
      {this.id,
      this.name,
      this.guardName,
      this.createdAt,
      this.updatedAt,
      this.pivot});

  Roles.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    guardName = json['guard_name'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    pivot = json['pivot'] != null ? new Pivot.fromJson(json['pivot']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    data['guard_name'] = this.guardName;
    data['created_at'] = this.createdAt;
    data['updated_at'] = this.updatedAt;
    if (this.pivot != null) {
      data['pivot'] = this.pivot!.toJson();
    }
    return data;
  }
}

class Pivot {
  int? modelId;
  int? roleId;
  String? modelType;

  Pivot({this.modelId, this.roleId, this.modelType});

  Pivot.fromJson(Map<String, dynamic> json) {
    modelId = json['model_id'];
    roleId = json['role_id'];
    modelType = json['model_type'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['model_id'] = this.modelId;
    data['role_id'] = this.roleId;
    data['model_type'] = this.modelType;
    return data;
  }
}

class Match {
  int? id;
  int? catId;
  int? eventId;
  String? team1Image;
  String? team2Image;
  String? team1;
  String? team2;
  String? team1Slug;
  String? team2Slug;
  String? startDate;
  String? endDate;
  int? status;
  String? createdAt;
  String? updatedAt;

  Match(
      {this.id,
      this.catId,
      this.eventId,
      this.team1Image,
      this.team2Image,
      this.team1,
      this.team2,
      this.team1Slug,
      this.team2Slug,
      this.startDate,
      this.endDate,
      this.status,
      this.createdAt,
      this.updatedAt});

  Match.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    catId = json['cat_id'];
    eventId = json['event_id'];
    team1Image = json['team_1_image'];
    team2Image = json['team_2_image'];
    team1 = json['team_1'];
    team2 = json['team_2'];
    team1Slug = json['team_1_slug'];
    team2Slug = json['team_2_slug'];
    startDate = json['start_date'];
    endDate = json['end_date'];
    status = json['status'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['cat_id'] = this.catId;
    data['event_id'] = this.eventId;
    data['team_1_image'] = this.team1Image;
    data['team_2_image'] = this.team2Image;
    data['team_1'] = this.team1;
    data['team_2'] = this.team2;
    data['team_1_slug'] = this.team1Slug;
    data['team_2_slug'] = this.team2Slug;
    data['start_date'] = this.startDate;
    data['end_date'] = this.endDate;
    data['status'] = this.status;
    data['created_at'] = this.createdAt;
    data['updated_at'] = this.updatedAt;
    return data;
  }
}

class Ques {
  int? id;
  int? matchId;
  String? question;
  int? result;
  int? limit;
  String? endTime;
  int? status;
  String? createdAt;
  String? updatedAt;

  Ques(
      {this.id,
      this.matchId,
      this.question,
      this.result,
      this.limit,
      this.endTime,
      this.status,
      this.createdAt,
      this.updatedAt});

  Ques.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    matchId = json['match_id'];
    question = json['question'];
    result = json['result'];
    limit = json['limit'];
    endTime = json['end_time'];
    status = json['status'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['match_id'] = this.matchId;
    data['question'] = this.question;
    data['result'] = this.result;
    data['limit'] = this.limit;
    data['end_time'] = this.endTime;
    data['status'] = this.status;
    data['created_at'] = this.createdAt;
    data['updated_at'] = this.updatedAt;
    return data;
  }
}

class Betoption {
  int? id;
  int? questionId;
  int? matchId;
  String? optionName;
  String? investAmount;
  String? returnAmount;
  String? minAmo;
  String? ratio1;
  String? ratio2;
  String? betLimit;
  int? status;
  Null? matchStatus;
  String? createdAt;
  String? updatedAt;

  Betoption(
      {this.id,
      this.questionId,
      this.matchId,
      this.optionName,
      this.investAmount,
      this.returnAmount,
      this.minAmo,
      this.ratio1,
      this.ratio2,
      this.betLimit,
      this.status,
      this.matchStatus,
      this.createdAt,
      this.updatedAt});

  Betoption.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    questionId = json['question_id'];
    matchId = json['match_id'];
    optionName = json['option_name'];
    investAmount = json['invest_amount'];
    returnAmount = json['return_amount'];
    minAmo = json['min_amo'];
    ratio1 = json['ratio1'];
    ratio2 = json['ratio2'];
    betLimit = json['bet_limit'];
    status = json['status'];
    matchStatus = json['match_status'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['question_id'] = this.questionId;
    data['match_id'] = this.matchId;
    data['option_name'] = this.optionName;
    data['invest_amount'] = this.investAmount;
    data['return_amount'] = this.returnAmount;
    data['min_amo'] = this.minAmo;
    data['ratio1'] = this.ratio1;
    data['ratio2'] = this.ratio2;
    data['bet_limit'] = this.betLimit;
    data['status'] = this.status;
    data['match_status'] = this.matchStatus;
    data['created_at'] = this.createdAt;
    data['updated_at'] = this.updatedAt;
    return data;
  }
}
