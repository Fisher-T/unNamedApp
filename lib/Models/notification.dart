import 'package:cloud_firestore/cloud_firestore.dart';

class NotificationsModel {
  String? type;
  String? fullName;
  String? userId;
  String? avatarURL;
  Timestamp? createdAt;

  NotificationsModel(
    this.type,
    this.fullName,
    this.userId,
    this.avatarURL,
    this.createdAt,
  );

  NotificationsModel.fromJson(Map<String, dynamic> json) {
    type = json['type'];
    fullName = json['fullName'];
    userId = json['userId'];
    avatarURL = json['avatarURL'];
    createdAt = json['createdAt'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['type'] = type;
    data['fullName'] = fullName;
    data['userId'] = userId;
    data['avatarURL'] = avatarURL;
    data['createdAt'] = createdAt;
    return data;
  }
}
