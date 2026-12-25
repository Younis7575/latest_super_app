import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:fuodz/streaming/model/content/fetch_home_page.dart';
import 'package:fuodz/streaming/utils/extension.dart';

class CommonFun {
  static String getCategoryList(List<Category> value) {
    List<String> data = value.map((e) => e.title ?? '').toList();
    return '#${data.join('  #')}';
  }

  

  static String timeAgo(String time) {
    DateTime d = DateTime.parse(time);
    Duration diff = DateTime.now().difference(d);
    if (diff.inDays > 30) {
      return DateFormat('dd MMM, yyyy', 'en').format(d);
    }
    if (diff.inDays > 7) {
      return "${(diff.inDays / 7).floor()} ${(diff.inDays / 7).floor() == 1 ? "Week" : "Weeks"} ago";
    }
    if (diff.inDays > 0) {
      return "${diff.inDays} ${diff.inDays == 1 ? "Day" : "Days"} ago";
    }
    if (diff.inHours > 0) {
      return "${diff.inHours} ${diff.inHours == 1 ? "Hour" : "Hours"} ago";
    }
    if (diff.inMinutes > 0) {
      return "${diff.inMinutes} ${diff.inMinutes == 1 ? "Minute" : "Minutes"} ago";
    }
    return "Just now";
  }

  static Episode getEpisode(
      {required int seasonIndex,
      required int episodeIndex,
      required List<Season> seasons}) {
    if (seasons.isNotEmpty) {
      List<Episode> episodes = seasons[seasonIndex].episodes ?? [];
      if (episodes.isNotEmpty) {
        return episodes[episodeIndex];
      }
    }
    return Episode();
  }

  static String getVideoUrl(
      Content content, int seasonIndex, int episodeIndex) {
    String url = '';
    if (content.contentType == 1) {
      if ((content.sourceType ?? 0) <= 6) {
        url = content.sourceUrl ?? '';
      } else {
        url = (content.sourceUrl ?? '').baseUrl;
      }
    } else {
      List<Season> seasons = content.seasons ?? [];
      if (seasons.isNotEmpty) {
        List<Episode> episodes = seasons[seasonIndex].episodes ?? [];
        if (episodes.isNotEmpty) {
          Episode episode = episodes[episodeIndex];

          if ((episode.sourceType ?? 0) <= 6) {
            url = episode.sourceUrl ?? '';
          } else {
            url = (episode.sourceUrl ?? '').baseUrl;
          }
        }
      }
    }

    return url;
  }

  static int getContentId(Content data, int seasonIndex, int episodeIndex) {
    int contentId = -1;
    if (data.contentType == 1) {
      contentId = data.id ?? -1;
    } else {
      List<Season> seasons = data.seasons ?? [];
      if (seasons.isNotEmpty) {
        List<Episode> episodes = seasons[seasonIndex].episodes ?? [];
        if (episodes.isNotEmpty) {
          Episode episode = episodes[episodeIndex];
          contentId = episode.id ?? -1;
        }
      }
    }
    return contentId;
  }

  static String printDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, "0");
    String twoDigitMinutes = twoDigits(duration.inMinutes.remainder(60));
    String twoDigitSeconds = twoDigits(duration.inSeconds.remainder(60));
    if (twoDigits(duration.inHours) == '00') {
      return '$twoDigitMinutes:$twoDigitSeconds';
    }
    return "${twoDigits(duration.inHours)}:$twoDigitMinutes:$twoDigitSeconds";
  }

  static Future<void> loadUrl(String url) async {
    if (!await launchUrl(Uri.parse(url))) {
      throw Exception('Could not launch ');
    }
  }

  static List<Map<String, dynamic>> languages = [
    {
      'title': 'عربي',
      'subHeading': 'Arabic',
      'key': 'ar',
    },
    {
      'title': 'dansk',
      'subHeading': 'Danish',
      'key': 'da',
    },
    {
      'title': 'Nederlands',
      'subHeading': 'Dutch',
      'key': 'nl',
    },
    {
      'title': 'English',
      'subHeading': 'English',
      'key': 'en',
    },
    {
      'title': 'Français',
      'subHeading': 'French',
      'key': 'fr',
    },
    {
      'title': 'Deutsch',
      'subHeading': 'German',
      'key': 'de',
    },
    {
      'title': 'Ελληνικά',
      'subHeading': 'Greek',
      'key': 'el',
    },
    {
      'title': 'हिंदी',
      'subHeading': 'Hindi',
      'key': 'hi',
    },
    {
      'title': 'bahasa Indonesia',
      'subHeading': 'Indonesian',
      'key': 'id',
    },
    {
      'title': 'Italiano',
      'subHeading': 'Italian',
      'key': 'it',
    },
    {
      'title': '日本',
      'subHeading': 'Japanese',
      'key': 'ja',
    },
    {
      'title': '한국인',
      'subHeading': 'Korean',
      'key': 'ko',
    },
    {
      'title': 'Norsk Bokmal',
      'subHeading': 'Norwegian Bokmal',
      'key': 'nb',
    },
    {
      'title': 'Polski',
      'subHeading': 'Polish',
      'key': 'pl',
    },
    {
      'title': 'Português',
      'subHeading': 'Portuguese',
      'key': 'pt',
    },
    {
      'title': 'Русский',
      'subHeading': 'Russian',
      'key': 'ru',
    },
    {
      'title': '简体中文',
      'subHeading': 'Simplified Chinese',
      'key': 'zh',
    },
    {
      'title': 'Español',
      'subHeading': 'Spanish',
      'key': 'es',
    },
    {
      'title': 'แบบไทย',
      'subHeading': 'Thai',
      'key': 'th',
    },
    {
      'title': 'Türkçe',
      'subHeading': 'Turkish',
      'key': 'tr',
    },
    {
      'title': 'Tiếng Việt',
      'subHeading': 'Vietnamese',
      'key': 'vi',
    },
  ];
}
