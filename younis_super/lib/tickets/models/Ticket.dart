import 'package:fuodz/utils/safe.dart';
// class Ticket {
//   final String filmId;
//   final String session;
//   final String history;
//   final String roomName;
//   final String room;
//   final String uid;
//   final List chair;
//   final String movieName;
//   Ticket(
//       {required this.filmId,
//       required this.session,
//       required this.movieName,
//       required this.roomName,
//       required this.history,
//       required this.uid,
//       required this.chair,
//       required this.room});

//   static Ticket fromJson(Map<String, dynamic> json) => Ticket(
//       filmId: json['movie_id'].toString(),
//       session: json['session']['name'].toString(),
//       history: json['history'].toString(),
//       uid: json['user_id'].toString(),
//       movieName: TicketMovie.fromJson(json['movie']).name,
//       roomName: TicketChair.fromJson(json['room']).name,
//       chair: (json['chair']).split(','),
//       room: json['room_id'].toString());

//   Map<String, dynamic> toMap() {
//     return {
//       'FilmId': filmId,
//       'session': session,
//       'history': history,
//       'uid': uid,
//       'chair': chair,
//       'room': room
//     };
//   }
// }

// class TicketMovie {
//   String name;
//   TicketMovie({required this.name});
//   static TicketMovie fromJson(Map<String, dynamic> json) =>
//       TicketMovie(name: json['name']);
// }

// class TicketChair {
//   String name;
//   TicketChair({required this.name});
//   static TicketChair fromJson(Map<String, dynamic> json) =>
//       TicketChair(name: json['name']);
// }


class Ticket {
  final String filmId;
  final String session;
  final String history;
  final String roomName;
  final String room;
  final String uid;
  final List chair;
  final String movieName;
  Ticket(
      {required this.filmId,
      required this.session,
      required this.movieName,
      required this.roomName,
      required this.history,
      required this.uid,
      required this.chair,
      required this.room});
      static Ticket fromJson(Map<String, dynamic> json) => Ticket(
    filmId: json['movie_id']?.toString() ?? '',
    session: json['session']?['name']?.toString() ?? 'Unknown Session',
    history: json['history']?.toString() ?? '',
    uid: json['user_id']?.toString() ?? '',
    movieName: json['movie'] != null ? TicketMovie.fromJson(json['movie']).name : 'Unknown Movie',
    roomName: json['room'] != null ? TicketChair.fromJson(json['room']).name : 'Unknown Room',
    chair: json['chair'] != null ? json['chair'].toString().split(',') : [],
    room: json['room_id']?.toString() ?? '');



  // static Ticket fromJson(Map<String, dynamic> json) => Ticket(
  //     filmId: json['movie_id'].toString(),
  //     session: json['session']['name'].toString(),
  //     history: json['history'].toString(),
  //     uid: json['user_id'].toString(),
  //     movieName: TicketMovie.fromJson(json['movie']).name,
  //     roomName: TicketChair.fromJson(json['room']).name,
  //     chair: (json['chair']).split(','),
  //     room: json['room_id'].toString());



  Map<String, dynamic> toMap() {
    return {
      'FilmId': filmId,
      'session': session,
      'history': history,
      'uid': uid,
      'chair': chair,
      'room': room
    };
  }
}

class TicketMovie {
  String name;
  TicketMovie({required this.name});
  static TicketMovie fromJson(Map<String, dynamic> json) =>
      TicketMovie(name: Safe.str(json['name']));
}

class TicketChair {
  String name;
  TicketChair({required this.name});
  static TicketChair fromJson(Map<String, dynamic> json) =>
      TicketChair(name: Safe.str(json['name']));
}
