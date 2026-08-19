import 'package:cloud_firestore/cloud_firestore.dart';

class AppUser {
  String? id;
  String? userId;
  String? firstName;
  String? lastName;
  String? fullName;
  String? position;
  String? mobileNumber;
  String? workNumber;
  String? companyName;
  String? email;
  String? password;
  String? avatarURL;
  String? backgroundImage;
  String? companyLogo;
  // String? fcmToken;
  String? notes;
  String? subscriptionId;
  bool? auth;

  AppUser({
    this.id,
    this.userId,
    this.firstName,
    this.lastName,
    this.fullName,
    this.position,
    this.mobileNumber,
    this.workNumber,
    this.companyName,
    this.email,
    this.password,
    this.avatarURL =
        'https://firebasestorage.googleapis.com/v0/b/UnNamedApp-799d1.appspot.com/o/Avatars%2Fdefault-profile.jpg?alt=media&token=7e45655d-c208-4daa-a418-6b90326ff67d',
    this.backgroundImage,
    this.companyLogo,
    this.subscriptionId,
    this.notes,
    this.auth,
  });

  AppUser.fromSnapshot(DocumentSnapshot snapshot)
      : this.fromMap(
          snapshot.data() as Map<String, dynamic>,
          docId: snapshot.id,
        );

  AppUser.fromMap(Map<String, dynamic> map, {String? docId}) {
    id = docId ?? '';
    firstName = map['firstName'] ?? '';
    lastName = map['lastName'] ?? '';
    fullName = map['fullName'] != null ? map['fullName'].toString() : '';
    position = map['position'] != null ? map['position'].toString() : '';
    mobileNumber = map['mobileNumber'] ?? '';
    workNumber = map['workNumber'] ?? '';
    companyName = map['companyName'] ?? '';
    email = map['email'] ?? '';
    avatarURL = map['avatarURL'] != null ? map['avatarURL'].toString() : '';
    backgroundImage =
        map['backgroundImage'] != null ? map['backgroundImage'].toString() : '';
    companyLogo =
        map['companyLogo'] != null ? map['companyLogo'].toString() : '';
    subscriptionId = map['subscriptionId'] ?? '';
    auth = map['auth'] ?? false;
  }

  AppUser.fromJson(Map<String, dynamic> json)
      : id = json['id'] ?? '',
        firstName = json['firstName'] ?? '',
        lastName = json['lastName'] ?? '',
        fullName = json['fullName'] ?? '',
        position = json['position'] ?? '',
        mobileNumber = json['mobileNumber'] ?? '',
        workNumber = json['workNumber'] ?? '',
        companyName = json['companyName'] ?? '',
        email = json['email'] ?? '',
        avatarURL = json['avatarURL'] ?? '',
        backgroundImage = json['backgroundImage'] ?? '',
        companyLogo = json['companyLogo'] ?? '',
        subscriptionId = json['subscriptionId'] ?? '',
        auth = (json['auth'] != null && json['auth'] != false)
            ? json['auth']
            : false;

  Map toMap() {
    var map = <String, dynamic>{};
    id != null ? map["id"] = id : id = null;
    firstName != null ? map["firstName"] = firstName : firstName = null;
    lastName != null ? map["lastName"] = lastName : lastName = null;
    fullName = map["fullName"] = "${map["firstName"]} ${map["lastName"]}";
    position != null ? map['position'] = position : position = null;
    mobileNumber != null
        ? map["mobileNumber"] = mobileNumber
        : mobileNumber = null;
    workNumber != null ? map["workNumber"] = workNumber : workNumber = null;
    companyName != null ? map["companyName"] = companyName : companyName = null;
    email != null ? map["email"] = email : email = null;
    avatarURL != null ? map["avatarURL"] = avatarURL : avatarURL = null;
    backgroundImage != null
        ? map["backgroundImage"] = backgroundImage
        : backgroundImage = null;
    companyLogo != null ? map["companyLogo"] = companyLogo : companyLogo = null;
    // fcmToken != null ? map["fcmToken"] = fcmToken : fcmToken = null;
    notes != null ? map["notes"] = notes : notes = null;
    subscriptionId != null
        ? map["subscriptionId"] = subscriptionId
        : subscriptionId = null;
    auth != null ? map["auth"] = auth : auth = null;
    return map;
  }

  Map<String, dynamic> toJson() {
    Map<String, dynamic> map = <String, dynamic>{};
    id != null ? map["id"] = id : id = null;
    firstName != null ? map["firstName"] = firstName : firstName = '';
    lastName != null ? map["lastName"] = lastName : lastName = '';
    (firstName != '' || lastName != '')
        ? map["fullName"] = "$firstName $lastName"
        : fullName = null;
    position != null ? map["position"] = position : position = '';
    mobileNumber != null
        ? map["mobileNumber"] = mobileNumber
        : mobileNumber = null;
    workNumber != null ? map["workNumber"] = workNumber : workNumber = null;
    companyName != null ? map["companyName"] = companyName : companyName = null;
    email != null ? map["email"] = email : email = null;
    avatarURL != null ? map["avatarURL"] = avatarURL : avatarURL = null;
    backgroundImage != null
        ? map["backgroundImage"] = backgroundImage
        : backgroundImage = null;
    companyLogo != null ? map["companyLogo"] = companyLogo : companyLogo = null;
    subscriptionId != null
        ? map["subscriptionId"] = subscriptionId
        : subscriptionId = null;
    auth != null ? map["auth"] = auth : auth = null;
    return map;
  }

  @override
  String toString() {
    var map = toMap();
    id != null ? map["id"] = id : id = null;
    firstName != null ? map["firstName"] = firstName : firstName = null;
    lastName != null ? map["lastName"] = lastName : lastName = null;
    fullName != null
        ? map["fullName"] = "$firstName $lastName"
        : fullName = null;
    position != null ? map["position"] = position : position = '';
    mobileNumber != null
        ? map["mobileNumber"] = mobileNumber
        : mobileNumber = null;
    workNumber != null ? map["workNumber"] = workNumber : workNumber = null;
    companyName != null ? map["companyName"] = companyName : companyName = null;
    email != null ? map["email"] = email : email = null;
    avatarURL != null ? map["avatarURL"] = avatarURL : avatarURL = null;
    backgroundImage != null
        ? map["backgroundImage"] = backgroundImage
        : backgroundImage = null;
    companyLogo != null ? map["companyLogo"] = companyLogo : companyLogo = null;
    subscriptionId != null
        ? map["subscriptionId"] = subscriptionId
        : subscriptionId = null;
    auth != null ? map["auth"] = auth : auth = null;
    return map.toString();
  }

  factory AppUser.fromDocument(DocumentSnapshot doc) {
    return AppUser(
      id: doc['id'],
      firstName: doc['firstName'],
      lastName: doc['lastName'],
      fullName: doc['fullName'],
      position: doc['position'],
      mobileNumber: doc['mobileNumber'],
      workNumber: doc['workNumber'],
      companyName: doc['companyName'],
      email: doc['email'],
      avatarURL: doc['avatarURL'],
      backgroundImage: doc['backgroundImage'],
      companyLogo: doc['companyLogo'],
      subscriptionId: doc['subscriptionId'],
      notes: doc['notes'],
      auth: doc['auth'],
    );
  }
}
