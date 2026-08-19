import 'dart:convert';
import 'package:UnNamedApp/Utilities/CommonUtils.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../Models/user.dart';
import '../Screens/Chat/MessageScreen.dart';
import '../Utilities/Firebase.dart';

class UserService extends ChangeNotifier {
  AppUser currentUser = AppUser();
  final FirebaseAuth _auth = FirebaseAuth.instance;

  AppUser? _userFromFirebaseUser(User? user) {
    return user != null ? AppUser(id: user.uid) : null;
  }

  Stream<AppUser?> get user {
    return _auth
        .authStateChanges()
        .map((User? user) => _userFromFirebaseUser(user!));
  }

  //FOR THE CHAT SCREEN __________________________________________________
  Future<Stream<QuerySnapshot>> getUserByUserName(String firstName) async {
    return FirebaseFirestore.instance
        .collection('Users')
        .where('firstName', isEqualTo: firstName)
        .snapshots();
  }

  Future addMessage(String? chatRoomId, String messageId,
      Map<String, dynamic> messageInfoMap) async {
    return FirebaseFirestore.instance
        .collection("ChatRooms")
        .doc(chatRoomId)
        .collection("Chats")
        .doc(messageId)
        .set(messageInfoMap);
  }

  updateLastMessageSend(
      String? chatRoomId, Map<String, dynamic> lastMessageInfoMap) async {
    return FirebaseFirestore.instance
        .collection("ChatRooms")
        .doc(chatRoomId)
        .update(lastMessageInfoMap);
  }

  createChatRoom(
      String chatRoomId, Map<String, dynamic> chatRoomInfoMap) async {
    final snapShot = await FirebaseFirestore.instance
        .collection("ChatRooms")
        .doc(chatRoomId)
        .get();

    if (snapShot.exists) {
      // Chatroom already exists
      return true;
    } else {
      // Chatroom does not exist
      return FirebaseFirestore.instance
          .collection("ChatRooms")
          .doc(chatRoomId)
          .set(chatRoomInfoMap);
    }
  }

  checkOrCreateChatRoom(BuildContext context, String usersEmail,
      String contactsEmail, String contactsName) async {
    var chatRoomId = usersEmail + '_' + contactsEmail;
    var snapShot = await FirebaseFirestore.instance
        .collection("ChatRooms")
        .doc(chatRoomId)
        .get();

    if (snapShot.exists) {
      // Chatroom already exists
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => MessageScreen(
              contactsName, firebaseAuth.currentUser!.uid, chatRoomId),
        ),
      );
    } else {
      chatRoomId = contactsEmail + '_' + usersEmail;
      snapShot = await FirebaseFirestore.instance
          .collection("ChatRooms")
          .doc(chatRoomId)
          .get();
      if (snapShot.exists) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => MessageScreen(
                contactsName, firebaseAuth.currentUser!.uid, chatRoomId),
          ),
        );
      } else {
        Map<String, dynamic> chatRoomInfoMap = {
          "users": [usersEmail, contactsEmail]
        };
        // Chatroom does not exist
        FirebaseFirestore.instance
            .collection("ChatRooms")
            .doc(chatRoomId)
            .set(chatRoomInfoMap);
        return Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => MessageScreen(
                contactsName, firebaseAuth.currentUser!.uid, chatRoomId),
          ),
        );
      }
    }
  }

  Future<Stream<QuerySnapshot>> getChatRoomMessages(chatRoomId) async {
    return FirebaseFirestore.instance
        .collection("ChatRooms")
        .doc(chatRoomId)
        .collection("Chats")
        .orderBy("timestamp", descending: true)
        .snapshots();
  }

  Future<Stream<QuerySnapshot>> getChatRooms(String currentUserEmail) async {
    return FirebaseFirestore.instance
        .collection("ChatRooms")
        .orderBy("lastMessageSendTs", descending: true)
        //fix Descending later
        .where("users", arrayContains: currentUserEmail)
        .snapshots();
  }

  Future<QuerySnapshot> getContactInfo(String? contactEmail) async {
    return await FirebaseFirestore.instance
        .collection("Users")
        .where("email", isEqualTo: contactEmail)
        .get();
  }
  // _____________________________________________________________________

  Future<AppUser> registerEmail(AppUser appUser, BuildContext context) async {
    try {
      await firebaseAuth
          .createUserWithEmailAndPassword(
              email: appUser.email!, password: appUser.password!)
          .then((newUser) async {
        appUser.id = newUser.user?.uid;
        currentUser = appUser;
        currentUser.auth = true;
        await createUserCollection(appUser, context);
        setCurrentUser(currentUser.toJson());
        notifyListeners();
        CommonUtils.showSnackBar(
          context,
          "User Registered. Please login",
        );
      });
    } on FirebaseAuthException catch (e) {
      currentUser.auth = false;
      if (e.code == 'weak-password') {
        CommonUtils.showSnackBar(context, "The password provided is too weak.",
            error: true);
      } else if (e.code == 'email-already-in-use') {
        CommonUtils.showSnackBar(
            context, "The account already exists for that email",
            error: true);
      } else if (e.code == 'invalid-email') {
        CommonUtils.showSnackBar(context, "Your email is invalid", error: true);
      }
    }

    return currentUser;
  }

  Future<AppUser> loginEmail(AppUser? appUser, BuildContext context) async {
    try {
      UserCredential userCredential =
          await firebaseAuth.signInWithEmailAndPassword(
        email: appUser!.email!,
        password: appUser.password!,
      );
      appUser.id = userCredential.user?.uid;
      currentUser = AppUser.fromSnapshot(
        await getUserCollection(appUser.id.toString()),
      );
      currentUser.auth = true;
      notifyListeners();
      setCurrentUser(currentUser.toJson());
    } on FirebaseAuthException catch (e) {
      currentUser.auth = false;
      if (e.code == 'account-exists-with-different-credential') {
        CommonUtils.showSnackBar(context, "Invalid credentials", error: true);
      }
    }

    return currentUser;
  }

  Future<void> resetPassword(AppUser appUser) async {
    await FirebaseAuth.instance.sendPasswordResetEmail(email: appUser.email!);
  }

  Future<void> createUserCollection(
      AppUser appUser, BuildContext context) async {
    try {
      await usersRef.doc(appUser.id).set(appUser.toJson());
    } on FirebaseException {
      CommonUtils.showSnackBar(context, "Cannot create user", error: true);
    }
  }

  Future<DocumentSnapshot> getUserCollection(String userId) async {
    return await usersRef.doc(userId).get();
  }

  Future<AppUser> getUserById({required String id}) async {
    DocumentSnapshot doc = await usersRef.doc(id).get();
    AppUser currentUser = AppUser.fromMap(
      doc.data() as Map<String, dynamic>,
      docId: doc.id,
    );
    return currentUser;
  }

  Future getLiveUsersCollection() async {
    return await FirebaseFirestore.instance.collection("live").get();
  }

  Future<void> setCurrentUser(userJson) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('current_user', jsonEncode(userJson));
  }

  Future<AppUser> getCurrentUser() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    if (prefs.containsKey('current_user')) {
      currentUser = AppUser.fromJson(
        jsonDecode(prefs.getString('current_user')!),
      );
      currentUser.auth = true;
      notifyListeners();
    } else {
      currentUser.auth = false;
    }

    return currentUser;
  }

  Future<bool> logout() async {
    currentUser = AppUser();
    notifyListeners();
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await firebaseAuth.signOut();
    await prefs.remove('current_user');
    return prefs.containsKey('current_user');
  }

  Future<Query> loadUserQuery({
    String filterBy = "fullName",
    String? filterValue,
    String orderBy = "fullName",
    DocumentSnapshot? lastDocument,
    int? documentLimit,
  }) async {
    Query userQuery = usersRef;

    if (filterBy.isNotEmpty && filterValue!.isNotEmpty) {
      orderBy = filterBy;
      userQuery = userQuery
          .where(filterBy, isGreaterThanOrEqualTo: filterValue.toUpperCase())
          .where(filterBy,
              isLessThanOrEqualTo: filterValue.toUpperCase() + "\uf8ff")
          .orderBy(filterBy);
    } else {
      userQuery = userQuery.orderBy(orderBy);
    }

    // check for pagination
    if (lastDocument == null) {
      return userQuery.limit(documentLimit!);
    } else {
      return userQuery.limit(documentLimit!).startAfterDocument(lastDocument);
    }
  }

  Future<Map<String, dynamic>> getSystemUserInterests() async {
    final DocumentSnapshot documentSnapshot =
        await systemRef.doc("user_interests").get();

    final data = documentSnapshot.data();

    return data as Map<String, dynamic>;
  }

  Future<bool> updateUser(AppUser appUser) async {
    return await usersRef
        .doc(firebaseAuth.currentUser!.uid)
        .update(appUser.toJson())
        .then((value) async {
      currentUser = appUser;
      setCurrentUser(currentUser.toJson());
      notifyListeners();
      return true;
    }).catchError((error) {
      return false;
    });
  }

  Future<QuerySnapshot> loadMatchingUsers(
      List<dynamic> interests, List<String> ignoreIds) async {
    return await usersRef.where("interests", arrayContainsAny: interests).get();
  }
}
