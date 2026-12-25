// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:fuodz/tickets/models/Chairs.dart';
// import 'package:fuodz/tickets/models/Movies.dart';
// import 'package:fuodz/tickets/models/RoomFull.dart';
// import 'package:fuodz/tickets/models/upload_ticket_controller.dart';
//
// class FirestroeService {
//   static Stream<List<Movies>> readFilms() => FirebaseFirestore.instance
//       .collection('movies')
//       .snapshots()
//       .map((snapshot) =>
//           snapshot.docs.map((doc) => Movies.fromJson(doc.data())).toList());
//
//   static Stream<List<Chair>> readChair(String roomId) =>
//       FirebaseFirestore.instance
//           .collection('chairs')
//           .where('roomId', isEqualTo: roomId)
//           .orderBy('seatNo')
//           .snapshots()
//           .map((snapshot) =>
//               snapshot.docs.map((doc) => Chair.fromJson(doc.data())).toList());
//
//   static Stream<List<RoomFull>> readRoomFull(String ChairId, String history) =>
//       FirebaseFirestore.instance
//           .collection('chairs')
//           .doc(ChairId)
//           .collection('history')
//           .doc(history)
//           .collection('session')
//           .snapshots()
//           .map((snapshot) => snapshot.docs
//               .map((doc) => RoomFull.fromJson(doc.data()))
//               .toList());
//
//   static Stream<List<Ticket>> readTicket(String uid) =>
//       FirebaseFirestore.instance
//           .collection('Ticket')
//           .where('uid', isEqualTo: uid)
//           .snapshots()
//           .map((snapshot) =>
//               snapshot.docs.map((doc) => Ticket.fromJson(doc.data())).toList());
//
//   // static Stream<List<Kullanici>> readKullanici(String uid) => FirebaseFirestore
//   //     .instance
//   //     .collection('Kullanicilar')
//   //     .where('KullaniciId', isEqualTo: uid)
//   //     .snapshots()
//   //     .map((snapshot) =>
//   //         snapshot.docs.map((doc) => Kullanici.fromJson(doc.data())).toList());
//
//   static Future<void> addItem({
//     required String userUid,
//     required String session,
//     required String history,
//     required String TicketId,
//     required String movieId,
//     required List<String> chair,
//     required String room,
//   }) async {
//     DocumentReference documentReferencer =
//         FirebaseFirestore.instance.collection('Ticket').doc();
//     Map<String, dynamic> data = <String, dynamic>{
//       "TicketId": TicketId,
//       "session": session,
//       "history": history,
//       "movieId": movieId,
//       "uid": userUid,
//       "chair": chair,
//       "room": room
//     };
//     await documentReferencer
//         .set(data)
//         .whenComplete(() => print("Ticket Added"))
//         .catchError((e) => print(e));
//   }
// }
