class Chair {
  final String id;
  final String seatNo;
  final String roomId;
  final bool fullness;
  final String docId;
  bool isSelected;
  bool isReserved;


  Chair({
    required this.id,
    required this.seatNo,
    required this.roomId,
    required this.fullness,
    required this.docId,
    this.isSelected = false,
    this.isReserved = false,
  });

  static Chair fromJson(Map<String, dynamic> json) => Chair(
      id: json['docId'].toString(),
      seatNo: json['seatNo'].toString(),
      roomId: json['roomId'].toString(),
      fullness: json['fullness']==1?true:false,
      docId: json['docId'].toString());

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'roomId': roomId,
      'seatNo': seatNo,
      'fullness': fullness,
      'docId': docId
    };
  }
}
