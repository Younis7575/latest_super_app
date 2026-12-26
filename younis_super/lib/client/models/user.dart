import 'package:fuodz/utils/safe.dart';
import 'package:fuodz/services/auth.service.dart';
import 'package:fuodz/social/helper/date_extension.dart';
import 'package:fuodz/social/helper/enum.dart';
import 'package:fuodz/social/helper/localization_strings.dart';
import 'package:fuodz/social/model/chat_room_model.dart';
import 'package:fuodz/social/model/user_model.dart';
import 'package:get/get.dart';
import 'package:supercharged/supercharged.dart';

class User {
  int id;
  int? vendor_id;

  String name;
  String? code;
  String email;
  String phone;
  String? rawPhone;
  String? countryCode;
  String? type;
  String photo;
  String role;
  String? walletAddress;

  double rating = 0.0;
  double? balance = 0.0;
  bool isTaxiDriver = false;
  bool documentRequested;
  bool pendingDocumentApproval;
  bool isOnline;
  bool? hasMultipleVendors;

  String? bio = '';

  String? country = '';

  String? city = '';
  String? gender = ''; //sex : 1=male, 2=female, 3=others

  int coins = 0;
  bool? isReported = false;
  String? paypalId;

  int? isBioMetricLoginEnabled = 0;

  int commentPushNotificationStatus = 0;
  int likePushNotificationStatus = 0;

  FollowingStatus followingStatus = FollowingStatus.notFollowing;
  bool isFollower = false;
  bool isVerified = false;

  int? chatLastTimeOnline = 0;
  int accountCreatedWith = 0;

  int? totalPost = 0;
  int? totalMentions = 0;

  int? totalReels = 0;
  int? totalClubs = 0;

  int? totalFollowing = 0;
  int? totalFollower = 0;
  int? totalWinnerPost = 0;

  String? latitude;
  String? longitude;

  UserLiveCallDetail? liveCallDetail;
  GiftSummary? giftSummary;

  // next release
  int isDatingEnabled = 0;
  int chatDeleteTime = 0;

  String? dob;
  String? height;
  String? color;
  String? religion;
  int? maritalStatus;
  int? smoke;
  String? drink;
  String? qualification;
  String? occupation;

  int? experienceYear;
  int? experienceMonth;
  List<InterestModel>? interests;
  List<LanguageModel>? languages;

  int? profileCategoryTypeId = 0;
  String profileCategoryTypeName = 'Other';
  List<UserSetting>? userSetting;

  GenderType? genderType;
  bool isPrivate = false;

  User({
    required this.id,
    this.code,
    required this.rating,
    required this.name,
    required this.email,
    required this.isTaxiDriver,
    this.documentRequested = false,
    this.pendingDocumentApproval = false,
    required this.phone,
    this.rawPhone,
    this.type,
    this.balance,
    this.hasMultipleVendors,
    required this.isOnline,
    this.vendor_id,
    required this.countryCode,
    required this.photo,
    required this.role,
    required this.walletAddress,
    this.bio = '',
    this.followingStatus = FollowingStatus.notFollowing,
    this.isFollower = false,
    this.country = '',
    this.totalReels,
    this.city = '',
    this.gender = 'Male',
    this.totalPost = 0,
    this.profileCategoryTypeId,
    this.coins = 0,
    this.genderType,
    // this.genderType ,
    this.latitude,
    this.longitude,
    this.isReported = false,
    this.paypalId = '',
    this.isBioMetricLoginEnabled = 0,
    this.commentPushNotificationStatus = 0,
    this.likePushNotificationStatus = 0,
    totalMentions,
    totalFollower,
    totalFollowing,
    totalWinnerPost,
    isPrivate,
    totalClubs,
    chatLastTimeOnline,
    accountCreatedWith,
    isVerified,
    UserLiveCallDetail? liveCallDetail,
    GiftSummary? giftSummary,
    dob,
    height,
    color,
    religion,
    maritalStatus,
    smoke,
    drink,
    qualification,
    occupation,
    experienceMonth,
    experienceYear,
    List<InterestModel>? interests,
    profileCategoryTypeName,
    List<UserSetting>? userSetting,
  });

  factory User.fromJson(json) {
    return User(
      id: Safe.integer(json['id'] ?? 0),
      code: json['code'],
      name: json['name'].toString(),
      balance: json['balance'].toString().toDouble() ?? 0.00,
      rating: json['rating'].toString().toDouble() ?? 5.00,
      email: json['email'].toString(),
      vendor_id: json['vendor_id'] ?? 0,
      isOnline: json['is_online'] == 1 ? true : false,
      hasMultipleVendors: json['has_multiple_vendors'] != null
          ? (json['has_multiple_vendors'] ?? false)
          : false,
      phone: Safe.str(json['phone'] ?? ""),
      rawPhone: json['raw_phone'],
      type: json['type'],
      walletAddress: json['wallet_address'] ?? "",
      countryCode: json['country_code'],
      photo: Safe.str(json['photo'] ?? ""),
      role: Safe.str(json['role_name'] ?? "client"),
      isTaxiDriver: (json['is_taxi_driver'].toString().toInt() ?? 0) == 1,
      documentRequested: Safe.flag(json["document_requested"] == null
          ? false
          : json["document_requested"]),
      pendingDocumentApproval: Safe.flag(json["pending_document_approval"] == null
          ? false
          : json["pending_document_approval"]),
      bio: json['bio'],
      followingStatus: json['isFollowing'] == 0
          ? FollowingStatus.notFollowing
          : json['isFollowing'] == 1
              ? FollowingStatus.following
              : FollowingStatus.requested,
      isFollower: json['isFollower'] == 1,
      latitude: json['latitude'],
      longitude: json['longitude'],
      country: json['country'],
      city: json['city'],
      gender: json['sex'] == null ? '1' : json['sex'].toString(),
      // genderType = json['sex'] == '1'
      //     ? GenderType.male
      //     : json['sex'] == '2'
      //         ? GenderType.female
      //         : GenderType.other,
      totalPost: json['totalActivePost'] ?? json['totalPost'] ?? 0,
      totalReels: json['totalReel'] ?? 0,
      totalClubs: json['totalClub'] ?? 0,
      totalMentions: json['totalMention'] ?? 0,
      totalFollower: json['totalFollower'] ?? 0,
      totalFollowing: json['totalFollowing'] ?? 0,
      coins: Safe.integer(json['available_coin'] ?? 0),
      totalWinnerPost: json['totalWinnerPost'] ?? 0,
      isReported: json['is_reported'] == 1,
      isPrivate: json['profile_visibility'] == 2,
      chatLastTimeOnline: json['chat_last_time_online'],
      accountCreatedWith: json['account_created_with'] ?? 1,
      isVerified: json['is_verified'] == 1,

      paypalId: json['paypal_id'],
      // balance = (json['available_balance'] ?? '').toString(),
      isBioMetricLoginEnabled: json['is_biometric_login'],

      liveCallDetail: json['userLiveDetail'] != null
          ? UserLiveCallDetail.fromJson(json['userLiveDetail'])
          : null,
      giftSummary: json['giftSummary'] != null
          ? GiftSummary.fromJson(json['giftSummary'])
          : null,
      dob: json['dob'] ?? '',
      height: json['height'] ?? '121.0',
      color: json['color'] ?? '',
      religion: json['religion'] ?? '',
      maritalStatus: json['marital_status'],
      smoke: json['smoke_id'],
      drink: json['drinking_habit'],
      qualification: json['qualification'] ?? '',
      occupation: json['occupation'] ?? '',
      experienceMonth: json['work_experience_month'],
      experienceYear: json['work_experience_year'],
      interests: json['interest'] != null
          ? List<InterestModel>.from(
              json['interest'].map((x) => InterestModel.fromJson(Safe.map(x))))
          : null,

      profileCategoryTypeId: json['profile_category_type'] ?? 0,
      profileCategoryTypeName: json['profileCategoryName'] ?? 'Other',
      userSetting: json['userSetting'] != null
          ? List<UserSetting>.from(
              json['userSetting'].map((x) => UserSetting.fromJson(Safe.map(x))))
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'vendor_id': vendor_id,
      'code': code,
      'balance': balance,
      'name': name,
      'email': email,
      'phone': phone,
      'type': type,
      'raw_phone': rawPhone,
      'country_code': countryCode,
      'photo': photo,
      'role_name': role,
      'wallet_address': walletAddress,
      'is_online': isOnline,
      'has_multiple_vendors': hasMultipleVendors,
      'is_taxi_driver': isTaxiDriver ? 1 : 0,
      'document_requested': documentRequested,
      'pending_document_approval': pendingDocumentApproval,
    };
  }

  String get getInitials {
    List<String> nameParts = name.trim().split(' ');
    if (nameParts.length > 1) {
      return nameParts[0].substring(0, 1).toUpperCase() +
          nameParts[1].substring(0, 1).toUpperCase();
    } else {
      if (nameParts[0].isEmpty) {
        return '*';
      }
      return nameParts[0].substring(0, 1).toUpperCase();
    }
  }

  String get lastSeenAtTime {
    if (chatLastTimeOnline == null) {
      return offlineString.tr;
    }

    DateTime dateTime =
        DateTime.fromMillisecondsSinceEpoch(chatLastTimeOnline! * 1000).toUtc();
    // return '${lastSeenString.tr} ${timeago.format(dateTime)}';
    return '${lastSeenString.tr} ${dateTime.getTimeAgo}';
  }

  bool get isMe {
    // final

    return id == AuthServices.currentUser!.id;
  }

  bool get canUseDating {
    return gender != null && dob != null;
  }

  ChatRoomMember get toChatRoomMember {
    return ChatRoomMember(
        id: id, isAdmin: 0, roomId: 0, userDetail: this, userId: id);
  }

  RelationsRevealSetting get relationsRevealSetting {
    if (userSetting == null || (userSetting ?? []).isEmpty) {
      return RelationsRevealSetting.none;
    } else if (userSetting?.first.relationSetting == 1) {
      return RelationsRevealSetting.all;
    } else if (userSetting?.first.relationSetting == 2) {
      return RelationsRevealSetting.followers;
    }
    return RelationsRevealSetting.none;
  }

  bool get canViewRelations {
    if (relationsRevealSetting == RelationsRevealSetting.none) {
      return false;
    } else if (relationsRevealSetting == RelationsRevealSetting.followers &&
        followingStatus == FollowingStatus.following) {
      return true;
    } else {
      return true;
    }
  }
}
