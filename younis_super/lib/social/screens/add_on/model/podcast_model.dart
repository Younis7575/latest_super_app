import 'package:fuodz/utils/safe.dart';
import 'package:intl/intl.dart';

class HostModel {
  int id = 0;
  int categoryId = 0;
  String name = '';
  String webUrl = '';
  int isPaid = 0;
  int paidCoin = 0;
  String description = '';
  String image = '';
  String copyright = '';
  String categoryName = '';
  int isSubscribed = 0;
  int isFavorite = 0;
  int currentViewer = 0;

  HostModel();

  factory HostModel.fromJson(dynamic json) {
    HostModel model = HostModel();
    model.id = Safe.integer(json['id']);
    model.name = Safe.str(json['name']);
    model.categoryId = Safe.integer(json['category_id']);
    model.webUrl = Safe.str(json['web_url']);
    model.isPaid = Safe.integer(json['is_paid'] ?? 0);
    model.paidCoin = Safe.integer(json['paid_coin'] ?? 0);
    model.description = Safe.str(json['description'] ?? '');
    model.image = Safe.str(json['imageUrl']);
    model.copyright = Safe.str(json['copyright']);
    model.categoryName = Safe.str(json['categoryName']);
    model.isSubscribed = Safe.integer(json['is_subscribed'] ?? 0);
    model.isFavorite = Safe.integer(json['is_favorite'] ?? 0);
    model.currentViewer = Safe.integer(json['currentViewer'] ?? 0);

    return model;
  }

  bool get isLocked {
    return isPaid == 1 && isSubscribed == 0;
  }
}

class PodcastModel {
  int id = 0;
  String name = '';
  int podcastChannelId = 0;
  int categoryId = 0;
  String language = '';
  String ageGroup = '';
  String description = '';
  String image = '';
  String showTime = '';

  PodcastModel();

  factory PodcastModel.fromJson(dynamic json) {
    PodcastModel model = PodcastModel();
    model.id = Safe.integer(json['id']);
    model.name = Safe.str(json['name']);
    model.podcastChannelId = Safe.integer(json['podcast_channel_id']);
    model.categoryId = Safe.integer(json['category_id']);
    model.language = Safe.str(json['language']);
    model.ageGroup = Safe.str(json['age_group']);
    model.description = Safe.str(json['description'] ?? '');
    model.image = Safe.str(json['imageUrl']);
    model.showTime = DateFormat('dd-MM-yyyy hh:mm a').format(DateTime.fromMillisecondsSinceEpoch(Safe.integer(Safe.integer(json['show_time']) * 1000)));
    return model;
  }
}

class PodcastEpisodeModel {
  int id = 0;
  String name = '';
  int podcastShowId = 0;
  String episodePeriod = '';
  String imageUrl = '';
  String audioUrl = '';

  PodcastEpisodeModel();

  factory PodcastEpisodeModel.fromJson(dynamic json) {
    PodcastEpisodeModel model = PodcastEpisodeModel();
    model.id = Safe.integer(json['id']);
    model.name = Safe.str(json['name']);
    model.podcastShowId = Safe.integer(json['podcast_show_id']);
    model.episodePeriod = Safe.str(json['episode_period']);
    model.imageUrl = Safe.str(json['imageUrl']);
    model.audioUrl = Safe.str(json['audioUrl']);
    return model;
  }
}