import 'package:fuodz/utils/safe.dart';
class NewsModel {
  List<TopNews>? topNews;
  String? language;
  String? country;

  NewsModel({this.topNews, this.language, this.country});

  NewsModel.fromJson(Map<String, dynamic> json) {
    if (json['top_news'] != null) {
      topNews = <TopNews>[];
      json['top_news'].forEach((v) {
        topNews!.add(new TopNews.fromJson(Safe.map(v)));
      });
    }
    language = json['language'];
    country = json['country'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.topNews != null) {
      data['top_news'] = this.topNews!.map((v) => v.toJson()).toList();
    }
    data['language'] = this.language;
    data['country'] = this.country;
    return data;
  }
}

class TopNews {
  List<News>? news;

  TopNews({this.news});

  TopNews.fromJson(Map<String, dynamic> json) {
    if (json['news'] != null) {
      news = <News>[];
      json['news'].forEach((v) {
        news!.add(new News.fromJson(Safe.map(v)));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.news != null) {
      data['news'] = this.news!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class News {
  int? id;
  String? title;
  String? text;
  String? summary;
  String? url;
  String? image;
  String? video;
  String? publishDate;
  String? author;

  News(
      {this.id,
      this.title,
      this.text,
      this.summary,
      this.url,
      this.image,
      this.video,
      this.publishDate,
      this.author});

  News.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    title = json['title'];
    text = json['text'];
    summary = json['summary'];
    url = json['url'];
    image = json['image'];
    video = json['video'];
    publishDate = json['publish_date'];
    author = json['author'];

  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['title'] = this.title;
    data['text'] = this.text;
    data['summary'] = this.summary;
    data['url'] = this.url;
    data['image'] = this.image;
    data['video'] = this.video;
    data['publish_date'] = this.publishDate;
    data['author'] = this.author;
 
    return data;
  }
}
