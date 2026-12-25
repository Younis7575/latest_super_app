// class BookedTicketModel {
//   int? id;
//   int? userId;
//   String? chair;
//   String? history;
//   int? movieId;
//   int? roomId;
//   String? session;
//   String? status;
//   String? createdAt;
//   String? updatedAt;
//   String? formattedDateTime;
//   String? formattedDate;
//   String? formattedUpdatedDate;
//   String? photo;

//   BookedTicketModel({
//     this.id,
//     this.userId,
//     this.chair,
//     this.history,
//     this.movieId,
//     this.roomId,
//     this.session,
//     this.status,
//     this.createdAt,
//     this.updatedAt,
//     this.formattedDateTime,
//     this.formattedDate,
//     this.formattedUpdatedDate,
//     this.photo,
//   });

//   BookedTicketModel.fromJson(Map<String, dynamic> json) {
//     id = int.tryParse(json['id'].toString());
//     userId = int.tryParse(json['user_id'].toString());
//     chair = json['chair'];
//     history = json['history'];
//     movieId = int.tryParse(json['movie_id'].toString());
//     roomId = int.tryParse(json['room_id'].toString());
//     session = json['session'].toString();
//     status = json['status'].toString();
//     createdAt = json['created_at'].toString();
//     updatedAt = json['updated_at'].toString();
//     formattedDateTime = json['formatted_date_time'].toString();
//     formattedDate = json['formatted_date'];
//     formattedUpdatedDate = json['formatted_updated_date'].toString();
//     photo = json['photo'];
//   }

//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = <String, dynamic>{};
//     data['id'] = id;
//     data['user_id'] = userId;
//     data['chair'] = chair;
//     data['history'] = history;
//     data['movie_id'] = movieId;
//     data['room_id'] = roomId;
//     data['session'] = session;
//     data['status'] = status;
//     data['created_at'] = createdAt;
//     data['updated_at'] = updatedAt;
//     data['formatted_date_time'] = formattedDateTime;
//     data['formatted_date'] = formattedDate;
//     data['formatted_updated_date'] = formattedUpdatedDate;
//     data['photo'] = photo;
//     return data;
//   }
// }
