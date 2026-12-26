import 'package:fuodz/utils/safe.dart';
import 'package:fuodz/client/models/user.dart';
import 'package:fuodz/zocdoc/modals/Call_All_In_One.dart';

class HomeScreenModel {
  HomeScreenModel({
    List<BannerList>? slider,
    List<News>? news,
    List<SubCategory>? subCategory,
    List<Category>? category,
    List<Matches>? matches,
    List<UpComMatche>? upComMatche,
    List<WeeklyLeader>? weeklyLeader,
    List<Leader>? leader,
    bool? success,
  }) {
    _slider = slider;
    _news = news;
    _subCategory = subCategory;
    _category = category;
    _matches = matches;
    _upComMatche = upComMatche;
    _weeklyLeader = weeklyLeader;
    _leader = leader;
    _success = success;
  }

  HomeScreenModel.fromJson(dynamic json) {
    if (json['slider'] != null) {
      _slider = [];
      json['slider'].forEach((v) {
        _slider?.add(BannerList.fromJson(Safe.map(v)));
      });
    }
    if (json['news'] != null) {
      _news = [];
      json['news'].forEach((v) {
        _news?.add(News.fromJson(Safe.map(v)));
      });
    }
    if (json['sub_category'] != null) {
      _subCategory = [];
      json['sub_category'].forEach((v) {
        _subCategory?.add(SubCategory.fromJson(Safe.map(v)));
      });
    }
    if (json['category'] != null) {
      _category = [];
      json['category'].forEach((v) {
        _category?.add(Category.fromJson(Safe.map(v)));
      });
    }
    if (json['matches'] != null) {
      _matches = [];
      json['matches'].forEach((v) {
        _matches?.add(Matches.fromJson(Safe.map(v)));
      });
    }
    if (json['up_com_matche'] != null) {
      _upComMatche = [];
      json['up_com_matche'].forEach((v) {
        _upComMatche?.add(UpComMatche.fromJson(Safe.map(v)));
      });
    }
    if (json['weeklyLeader'] != null) {
      _weeklyLeader = [];
      json['weeklyLeader'].forEach((v) {
        _weeklyLeader?.add(WeeklyLeader.fromJson(Safe.map(v)));
      });
    }
    if (json['leader'] != null) {
      _leader = [];
      json['leader'].forEach((v) {
        _leader?.add(Leader.fromJson(Safe.map(v)));
      });
    }
    _success = json['success'];
  }

  List<BannerList>? _slider;
  List<News>? _news;
  List<SubCategory>? _subCategory;
  List<Category>? _category;
  List<Matches>? _matches;
  List<UpComMatche>? _upComMatche;
  List<WeeklyLeader>? _weeklyLeader;
  List<Leader>? _leader;
  bool? _success;

  List<BannerList>? get slider => _slider;
  List<News>? get news => _news;
  List<SubCategory>? get subCategory => _subCategory;
  List<Category>? get category => _category;
  List<Matches>? get matches => _matches;
  List<UpComMatche>? get upComMatche => _upComMatche;
  List<WeeklyLeader>? get weeklyLeader => _weeklyLeader;
  List<Leader>? get leader => _leader;
  bool? get success => _success;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};

    if (_slider != null) {
      map['slider'] = _slider?.map((v) => v.toJson()).toList();
    }
    if (_news != null) {
      map['news'] = _news?.map((v) => v.toJson()).toList();
    }
    if (_subCategory != null) {
      map['sub_category'] = _subCategory?.map((v) => v.toJson()).toList();
    }
    if (_category != null) {
      map['category'] = _category?.map((v) => v.toJson()).toList();
    }
    if (_matches != null) {
      map['matches'] = _matches?.map((v) => v.toJson()).toList();
    }
    if (_upComMatche != null) {
      map['up_com_matche'] = _upComMatche?.map((v) => v.toJson()).toList();
    }
    if (_weeklyLeader != null) {
      map['weeklyLeader'] = _weeklyLeader?.map((v) => v.toJson()).toList();
    }
    if (_leader != null) {
      map['leader'] = _leader?.map((v) => v.toJson()).toList();
    }
    map['success'] = _success;
    return map;
  }
}

class Leader {
  Leader({
    String? userId,
    String? totalPredictions,
    String? investAmount,
    User? user,
  }) {
    _userId = userId;
    _totalPredictions = totalPredictions;
    _investAmount = investAmount;
    _user = user;
  }

  Leader.fromJson(dynamic json) {
    _userId = json['user_id'].toString();
    _totalPredictions = json['total_predictions'].toString();
    _investAmount = json['investAmount'].toString();
    _user = json['user'] != null ? User.fromJson(json['user']) : null;
  }
  String? _userId;
  String? _totalPredictions;
  String? _investAmount;
  User? _user;

  String? get userId => _userId;
  String? get totalPredictions => _totalPredictions;
  String? get investAmount => _investAmount;
  User? get user => _user;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['user_id'] = _userId;
    map['total_predictions'] = _totalPredictions;
    map['investAmount'] = _investAmount;
    if (_user != null) {
      map['user'] = _user?.toJson();
    }
    return map;
  }
}

class WeeklyLeader {
  WeeklyLeader({
    String? userId,
    String? totalPredictions,
    String? investAmount,
    User? user,
  }) {
    _userId = userId;
    _totalPredictions = totalPredictions;
    _investAmount = investAmount;
    _user = user;
  }

  WeeklyLeader.fromJson(dynamic json) {
    _userId = json['user_id'].toString();
    _totalPredictions = json['total_predictions'].toString();
    _investAmount = json['investAmount'].toString();
    _user = json['user'] != null ? User.fromJson(json['user']) : null;
  }
  String? _userId;
  String? _totalPredictions;
  String? _investAmount;
  User? _user;

  String? get userId => _userId;
  String? get totalPredictions => _totalPredictions;
  String? get investAmount => _investAmount;
  User? get user => _user;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['user_id'] = _userId;
    map['total_predictions'] = _totalPredictions;
    map['investAmount'] = _investAmount;
    if (_user != null) {
      map['user'] = _user?.toJson();
    }
    return map;
  }
}

class UpComMatche {
  UpComMatche({
    num? id,
    String? catId,
    String? eventId,
    dynamic team1Image,
    dynamic team2Image,
    dynamic team1,
    dynamic team2,
    String? team1Slug,
    String? team2Slug,
    String? startDate,
    String? endDate,
    String? status,
    String? createdAt,
    String? updatedAt,
    String? imageUrlTeam1,
    String? imageUrlTeam2,
    Cat? cat,
    Event? event,
    List<Questions>? questions,
    List<Options>? options,
  }) {
    _id = id;
    _catId = catId;
    _eventId = eventId;
    _team1Image = team1Image;
    _team2Image = team2Image;
    _team1 = team1;
    _team2 = team2;
    _team1Slug = team1Slug;
    _team2Slug = team2Slug;
    _startDate = startDate;
    _endDate = endDate;
    _status = status;
    _createdAt = createdAt;
    _updatedAt = updatedAt;
    _imageUrlTeam1 = imageUrlTeam1;
    _imageUrlTeam2 = imageUrlTeam2;
    _cat = cat;
    _event = event;
    _questions = questions;
    _options = options;
  }

  UpComMatche.fromJson(dynamic json) {
    _id = json['id'];
    _catId = (json['cat_id']).toString();
    _eventId = json['event_id'].toString();
    _team1Image = json['team_1_image'];
    _team2Image = json['team_2_image'];
    _team1 = json['team_1'];
    _team2 = json['team_2'];
    _team1Slug = json['team_1_slug'].toString();
    _team2Slug = json['team_2_slug'].toString();
    _startDate = json['start_date'].toString();
    _endDate = json['end_date'].toString();
    _status = json['status'].toString();
    _createdAt = json['created_at'].toString();
    _updatedAt = json['updated_at'].toString();
    _imageUrlTeam1 = json['image_url_team_1'].toString();
    _imageUrlTeam2 = json['image_url_team_2'].toString();
    _cat = json['cat'] != null ? Cat.fromJson(json['cat']) : null;
    _event = json['event'] != null ? Event.fromJson(json['event']) : null;
    if (json['questions'] != null) {
      _questions = [];
      json['questions'].forEach((v) {
        _questions?.add(Questions.fromJson(Safe.map(v)));
      });
    }
    if (json['options'] != null) {
      _options = [];
      json['options'].forEach((v) {
        _options?.add(Options.fromJson(Safe.map(v)));
      });
    }
  }
  num? _id;
  String? _catId;
  String? _eventId;
  dynamic _team1Image;
  dynamic _team2Image;
  dynamic _team1;
  dynamic _team2;
  String? _team1Slug;
  String? _team2Slug;
  String? _startDate;
  String? _endDate;
  String? _status;
  String? _createdAt;
  String? _updatedAt;
  String? _imageUrlTeam1;
  String? _imageUrlTeam2;
  Cat? _cat;
  Event? _event;
  List<Questions>? _questions;
  List<Options>? _options;

  num? get id => _id;
  String? get catId => _catId;
  String? get eventId => _eventId;
  dynamic get team1Image => _team1Image;
  dynamic get team2Image => _team2Image;
  dynamic get team1 => _team1;
  dynamic get team2 => _team2;
  String? get team1Slug => _team1Slug;
  String? get team2Slug => _team2Slug;
  String? get startDate => _startDate;
  String? get endDate => _endDate;
  String? get status => _status;
  String? get createdAt => _createdAt;
  String? get updatedAt => _updatedAt;
  String? get imageUrlTeam1 => _imageUrlTeam1;
  String? get imageUrlTeam2 => _imageUrlTeam2;
  Cat? get cat => _cat;
  Event? get event => _event;
  List<Questions>? get questions => _questions;
  List<Options>? get options => _options;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['id'] = _id;
    map['cat_id'] = _catId;
    map['event_id'] = _eventId;
    map['team_1_image'] = _team1Image;
    map['team_2_image'] = _team2Image;
    map['team_1'] = _team1;
    map['team_2'] = _team2;
    map['team_1_slug'] = _team1Slug;
    map['team_2_slug'] = _team2Slug;
    map['start_date'] = _startDate;
    map['end_date'] = _endDate;
    map['status'] = _status;
    map['created_at'] = _createdAt;
    map['updated_at'] = _updatedAt;
    map['image_url_team_1'] = _imageUrlTeam1;
    map['image_url_team_2'] = _imageUrlTeam2;
    if (_cat != null) {
      map['cat'] = _cat?.toJson();
    }
    if (_event != null) {
      map['event'] = _event?.toJson();
    }
    if (_questions != null) {
      map['questions'] = _questions?.map((v) => v.toJson()).toList();
    }
    if (_options != null) {
      map['options'] = _options?.map((v) => v.toJson()).toList();
    }
    return map;
  }
}

class Options {
  Options({
    num? id,
    String? questionId,
    String? matchId,
    String? optionName,
    String? investAmount,
    String? returnAmount,
    String? minAmo,
    String? ratio1,
    String? ratio2,
    String? betLimit,
    String? status,
    String? createdAt,
    String? updatedAt,
  }) {
    _id = id;
    _questionId = questionId;
    _matchId = matchId;
    _optionName = optionName;
    _investAmount = investAmount;
    _returnAmount = returnAmount;
    _minAmo = minAmo;
    _ratio1 = ratio1;
    _ratio2 = ratio2;
    _betLimit = betLimit;
    _status = status;
    _createdAt = createdAt;
    _updatedAt = updatedAt;
  }

  Options.fromJson(dynamic json) {
    _id = json['id'];
    _questionId = json['question_id'].toString();
    _matchId = json['match_id'].toString();
    _optionName = json['option_name'].toString();
    _investAmount = json['invest_amount'].toString();
    _returnAmount = json['return_amount'].toString();
    _minAmo = json['min_amo'].toString();
    _ratio1 = json['ratio1'].toString();
    _ratio2 = json['ratio2'].toString();
    _betLimit = json['bet_limit'].toString();
    _status = json['status'].toString();
    _createdAt = json['created_at'].toString();
    _updatedAt = json['updated_at'].toString();
  }
  num? _id;
  String? _questionId;
  String? _matchId;
  String? _optionName;
  String? _investAmount;
  String? _returnAmount;
  String? _minAmo;
  String? _ratio1;
  String? _ratio2;
  String? _betLimit;
  String? _status;
  String? _createdAt;
  String? _updatedAt;

  num? get id => _id;
  String? get questionId => _questionId;
  String? get matchId => _matchId;
  String? get optionName => _optionName;
  String? get investAmount => _investAmount;
  String? get returnAmount => _returnAmount;
  String? get minAmo => _minAmo;
  String? get ratio1 => _ratio1;
  String? get ratio2 => _ratio2;
  String? get betLimit => _betLimit;
  String? get status => _status;
  String? get createdAt => _createdAt;
  String? get updatedAt => _updatedAt;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['id'] = _id;
    map['question_id'] = _questionId;
    map['match_id'] = _matchId;
    map['option_name'] = _optionName;
    map['invest_amount'] = _investAmount;
    map['return_amount'] = _returnAmount;
    map['min_amo'] = _minAmo;
    map['ratio1'] = _ratio1;
    map['ratio2'] = _ratio2;
    map['bet_limit'] = _betLimit;
    map['status'] = _status;
    map['created_at'] = _createdAt;
    map['updated_at'] = _updatedAt;
    return map;
  }
}

class Questions {
  Questions({
    num? id,
    String? matchId,
    String? question,
    String? result,
    String? limit,
    String? endTime,
    String? status,
    String? createdAt,
    String? updatedAt,
  }) {
    _id = id;
    _matchId = matchId;
    _question = question;
    _result = result;
    _limit = limit;
    _endTime = endTime;
    _status = status;
    _createdAt = createdAt;
    _updatedAt = updatedAt;
  }

  Questions.fromJson(dynamic json) {
    _id = json['id'];
    _matchId = json['match_id'].toString();
    _question = json['question'].toString();
    _result = json['result'].toString();
    _limit = json['limit'].toString();
    _endTime = json['end_time'].toString();
    _status = json['status'].toString();
    _createdAt = json['created_at'].toString();
    _updatedAt = json['updated_at'].toString();
  }
  num? _id;
  String? _matchId;
  String? _question;
  String? _result;
  String? _limit;
  String? _endTime;
  String? _status;
  String? _createdAt;
  String? _updatedAt;

  num? get id => _id;
  String? get matchId => _matchId;
  String? get question => _question;
  String? get result => _result;
  String? get limit => _limit;
  String? get endTime => _endTime;
  String? get status => _status;
  String? get createdAt => _createdAt;
  String? get updatedAt => _updatedAt;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['id'] = _id;
    map['match_id'] = _matchId;
    map['question'] = _question;
    map['result'] = _result;
    map['limit'] = _limit;
    map['end_time'] = _endTime;
    map['status'] = _status;
    map['created_at'] = _createdAt;
    map['updated_at'] = _updatedAt;
    return map;
  }
}

class Event {
  Event({
    num? id,
    String? catId,
    String? name,
    String? slug,
    String? status,
    String? createdAt,
    String? updatedAt,
    String? key,
  }) {
    _id = id;
    _catId = catId;
    _name = name;
    _slug = slug;
    _status = status;
    _createdAt = createdAt;
    _updatedAt = updatedAt;
    _key = key;
  }

  Event.fromJson(dynamic json) {
    _id = json['id'];
    _catId = json['cat_id'].toString();
    _name = json['name'].toString();
    _slug = json['slug'].toString();
    _status = json['status'].toString();
    _createdAt = json['created_at'].toString();
    _updatedAt = json['updated_at'].toString();
    _key = json['key'].toString();
  }
  num? _id;
  String? _catId;
  String? _name;
  String? _slug;
  String? _status;
  String? _createdAt;
  String? _updatedAt;
  String? _key;

  num? get id => _id;
  String? get catId => _catId;
  String? get name => _name;
  String? get slug => _slug;
  String? get status => _status;
  String? get createdAt => _createdAt;
  String? get updatedAt => _updatedAt;
  String? get key => _key;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['id'] = _id;
    map['cat_id'] = _catId;
    map['name'] = _name;
    map['slug'] = _slug;
    map['status'] = _status;
    map['created_at'] = _createdAt;
    map['updated_at'] = _updatedAt;
    map['key'] = _key;
    return map;
  }
}

class Cat {
  Cat({
    num? id,
    String? name,
    String? slug,
    String? status,
    String? createdAt,
    String? updatedAt,
    String? icon,
  }) {
    _id = id;
    _name = name;
    _slug = slug;
    _status = status;
    _createdAt = createdAt;
    _updatedAt = updatedAt;
    _icon = icon;
  }

  Cat.fromJson(dynamic json) {
    _id = json['id'];
    _name = json['name'].toString();
    _slug = json['slug'].toString();
    _status = json['status'].toString();
    _createdAt = json['created_at'].toString();
    _updatedAt = json['updated_at'].toString();
    _icon = json['icon'].toString();
  }
  num? _id;
  String? _name;
  String? _slug;
  String? _status;
  String? _createdAt;
  String? _updatedAt;
  String? _icon;

  num? get id => _id;
  String? get name => _name;
  String? get slug => _slug;
  String? get status => _status;
  String? get createdAt => _createdAt;
  String? get updatedAt => _updatedAt;
  String? get icon => _icon;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['id'] = _id;
    map['name'] = _name;
    map['slug'] = _slug;
    map['status'] = _status;
    map['created_at'] = _createdAt;
    map['updated_at'] = _updatedAt;
    map['icon'] = _icon;
    return map;
  }
}

class Matches {
  Matches({
    num? id,
    String? catId,
    String? eventId,
    dynamic team1Image,
    dynamic team2Image,
    dynamic team1,
    dynamic team2,
    String? team1Slug,
    String? team2Slug,
    String? startDate,
    String? endDate,
    String? status,
    String? createdAt,
    String? updatedAt,
    String? imageUrlTeam1,
    String? imageUrlTeam2,
    Cat? cat,
    Event? event,
    List<Questions>? questions,
    List<Options>? options,
  }) {
    _id = id;
    _catId = catId;
    _eventId = eventId;
    _team1Image = team1Image;
    _team2Image = team2Image;
    _team1 = team1;
    _team2 = team2;
    _team1Slug = team1Slug;
    _team2Slug = team2Slug;
    _startDate = startDate;
    _endDate = endDate;
    _status = status;
    _createdAt = createdAt;
    _updatedAt = updatedAt;
    _imageUrlTeam1 = imageUrlTeam1;
    _imageUrlTeam2 = imageUrlTeam2;
    _cat = cat;
    _event = event;
    _questions = questions;
    _options = options;
  }

  Matches.fromJson(dynamic json) {
    _id = json['id'];
    _catId = json['cat_id'].toString();
    _eventId = json['event_id'].toString();
    _team1Image = json['team_1_image'];
    _team2Image = json['team_2_image'];
    _team1 = json['team_1'];
    _team2 = json['team_2'];
    _team1Slug = json['team_1_slug'].toString();
    _team2Slug = json['team_2_slug'].toString();
    _startDate = json['start_date'].toString();
    _endDate = json['end_date'].toString();
    _status = json['status'].toString();
    _createdAt = json['created_at'].toString();
    _updatedAt = json['updated_at'].toString();
    _imageUrlTeam1 = json['image_url_team_1'].toString();
    _imageUrlTeam2 = json['image_url_team_2'].toString();
    _cat = json['cat'] != null ? Cat.fromJson(json['cat']) : null;
    _event = json['event'] != null ? Event.fromJson(json['event']) : null;
    if (json['questions'] != null) {
      _questions = [];
      json['questions'].forEach((v) {
        _questions?.add(Questions.fromJson(Safe.map(v)));
      });
    }
    if (json['options'] != null) {
      _options = [];
      json['options'].forEach((v) {
        _options?.add(Options.fromJson(Safe.map(v)));
      });
    }
  }
  num? _id;
  String? _catId;
  String? _eventId;
  dynamic _team1Image;
  dynamic _team2Image;
  dynamic _team1;
  dynamic _team2;
  String? _team1Slug;
  String? _team2Slug;
  String? _startDate;
  String? _endDate;
  String? _status;
  String? _createdAt;
  String? _updatedAt;
  String? _imageUrlTeam1;
  String? _imageUrlTeam2;
  Cat? _cat;
  Event? _event;
  List<Questions>? _questions;
  List<Options>? _options;

  num? get id => _id;
  String? get catId => _catId;
  String? get eventId => _eventId;
  dynamic get team1Image => _team1Image;
  dynamic get team2Image => _team2Image;
  dynamic get team1 => _team1;
  dynamic get team2 => _team2;
  String? get team1Slug => _team1Slug;
  String? get team2Slug => _team2Slug;
  String? get startDate => _startDate;
  String? get endDate => _endDate;
  String? get status => _status;
  String? get createdAt => _createdAt;
  String? get updatedAt => _updatedAt;
  String? get imageUrlTeam1 => _imageUrlTeam1;
  String? get imageUrlTeam2 => _imageUrlTeam2;
  Cat? get cat => _cat;
  Event? get event => _event;
  List<Questions>? get questions => _questions;
  List<Options>? get options => _options;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['id'] = _id;
    map['cat_id'] = _catId;
    map['event_id'] = _eventId;
    map['team_1_image'] = _team1Image;
    map['team_2_image'] = _team2Image;
    map['team_1'] = _team1;
    map['team_2'] = _team2;
    map['team_1_slug'] = _team1Slug;
    map['team_2_slug'] = _team2Slug;
    map['start_date'] = _startDate;
    map['end_date'] = _endDate;
    map['status'] = _status;
    map['created_at'] = _createdAt;
    map['updated_at'] = _updatedAt;
    map['image_url_team_1'] = _imageUrlTeam1;
    map['image_url_team_2'] = _imageUrlTeam2;
    if (_cat != null) {
      map['cat'] = _cat?.toJson();
    }
    if (_event != null) {
      map['event'] = _event?.toJson();
    }
    if (_questions != null) {
      map['questions'] = _questions?.map((v) => v.toJson()).toList();
    }
    if (_options != null) {
      map['options'] = _options?.map((v) => v.toJson()).toList();
    }
    return map;
  }
}

class Category {
  Category({
    num? id,
    String? name,
    String? slug,
    String? status,
    String? createdAt,
    String? updatedAt,
    String? icon,
  }) {
    _id = id;
    _name = name;
    _slug = slug;
    _status = status;
    _createdAt = createdAt;
    _updatedAt = updatedAt;
    _icon = icon;
  }

  Category.fromJson(dynamic json) {
    _id = json['id'];
    _name = json['name'].toString();
    _slug = json['slug'].toString();
    _status = json['status'].toString();
    _createdAt = json['created_at'].toString();
    _updatedAt = json['updated_at'].toString();
    _icon = json['icon'].toString();
  }
  num? _id;
  String? _name;
  String? _slug;
  String? _status;
  String? _createdAt;
  String? _updatedAt;
  String? _icon;

  num? get id => _id;
  String? get name => _name;
  String? get slug => _slug;
  String? get status => _status;
  String? get createdAt => _createdAt;
  String? get updatedAt => _updatedAt;
  String? get icon => _icon;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['id'] = _id;
    map['name'] = _name;
    map['slug'] = _slug;
    map['status'] = _status;
    map['created_at'] = _createdAt;
    map['updated_at'] = _updatedAt;
    map['icon'] = _icon;
    return map;
  }
}

class SubCategory {
  SubCategory({
    num? id,
    String? catId,
    String? name,
    String? slug,
    String? status,
    String? createdAt,
    String? updatedAt,
    String? key,
    Cat? cat,
  }) {
    _id = id;
    _catId = catId;
    _name = name;
    _slug = slug;
    _status = status;
    _createdAt = createdAt;
    _updatedAt = updatedAt;
    _key = key;
    _cat = cat;
  }

  SubCategory.fromJson(dynamic json) {
    _id = json['id'];
    _catId = json['cat_id'].toString();
    _name = json['name'].toString();
    _slug = json['slug'].toString();
    _status = json['status'].toString();
    _createdAt = json['created_at'].toString();
    _updatedAt = json['updated_at'].toString();
    _key = json['key'].toString();
    _cat = json['cat'] != null ? Cat.fromJson(json['cat']) : null;
  }
  num? _id;
  String? _catId;
  String? _name;
  String? _slug;
  String? _status;
  String? _createdAt;
  String? _updatedAt;
  String? _key;
  Cat? _cat;

  num? get id => _id;
  String? get catId => _catId;
  String? get name => _name;
  String? get slug => _slug;
  String? get status => _status;
  String? get createdAt => _createdAt;
  String? get updatedAt => _updatedAt;
  String? get key => _key;
  Cat? get cat => _cat;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['id'] = _id;
    map['cat_id'] = _catId;
    map['name'] = _name;
    map['slug'] = _slug;
    map['status'] = _status;
    map['created_at'] = _createdAt;
    map['updated_at'] = _updatedAt;
    map['key'] = _key;
    if (_cat != null) {
      map['cat'] = _cat?.toJson();
    }
    return map;
  }
}

class News {
  News({
    num? id,
    String? image,
    String? title,
    String? slug,
    String? description,
    String? blogCatId,
    String? createdAt,
    String? updatedAt,
    String? imageUrl,
  }) {
    _id = id;
    _image = image;
    _title = title;
    _slug = slug;
    _description = description;
    _blogCatId = blogCatId;
    _createdAt = createdAt;
    _updatedAt = updatedAt;
    _imageUrl = imageUrl;
  }

  News.fromJson(dynamic json) {
    _id = json['id'];
    _image = json['image'].toString();
    _title = json['title'].toString();
    _slug = json['slug'].toString();
    _description = json['description'].toString();
    _blogCatId = json['blog_cat_id'].toString();
    // _blogCatId = json["blog_cat_id"] is int
    //     ? json["blog_cat_id"].toString()
    //     : json["blog_cat_id"];
    _createdAt = json['created_at'].toString();
    _updatedAt = json['updated_at'].toString();
    _imageUrl = json['image_url'].toString();
  }
  num? _id;
  String? _image;
  String? _title;
  String? _slug;
  String? _description;
  String? _blogCatId;
  String? _createdAt;
  String? _updatedAt;
  String? _imageUrl;

  num? get id => _id;
  String? get image => _image;
  String? get title => _title;
  String? get slug => _slug;
  String? get description => _description;
  String? get blogCatId => _blogCatId;
  String? get createdAt => _createdAt;
  String? get updatedAt => _updatedAt;
  String? get imageUrl => _imageUrl;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['id'] = _id;
    map['image'] = _image;
    map['title'] = _title;
    map['slug'] = _slug;
    map['description'] = _description;
    map['blog_cat_id'] = _blogCatId;
    map['created_at'] = _createdAt;
    map['updated_at'] = _updatedAt;
    map['image_url'] = _imageUrl;
    return map;
  }
}
