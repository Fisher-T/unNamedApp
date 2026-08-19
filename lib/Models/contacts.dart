import 'dart:async';

import './user.dart';
import '../Services/UserServices.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class Contacts {
  final String companyName;
  final String fullName;

  const Contacts({
    required this.companyName,
    required this.fullName,
  });

  static Contacts fromJson(json) => Contacts(
        companyName: json["companyName"],
        fullName: json["fullName"],
      );

  Map<String, dynamic> toJson() {
    return {
      "companyName": companyName,
      "fullName": fullName,
    };
  }
}

class ContactListData {
  Future<Stream<List<AppUser>>> getContacts(
      BuildContext context, String query) async {
    StreamController<List<AppUser>>? streamController;
    UserService userService = UserService();
    DocumentSnapshot? lastDocument;
    final List<List<AppUser>> _allPagedResults = [];
    bool hasMore = true;
    // int documentLimit = 15;
    String? filterValue;

    loadUsers() async {
      if (!hasMore) return;

      Query pageUsersQuery = await userService.loadUserQuery(
        filterValue: filterValue,
        lastDocument: lastDocument,
        // documentLimit: documentLimit,
      );

      int currentRequestIndex = _allPagedResults.length;

      pageUsersQuery.snapshots().listen((userSnapshot) {
        if (userSnapshot.docs.isNotEmpty) {
          List<AppUser>? users;
          List<AppUser> toRemove = [];

          users = userSnapshot.docs
              .map(
                (snapshot) => AppUser.fromMap(
                    snapshot.data() as Map<String, dynamic>,
                    docId: snapshot.id),
              )
              .cast<AppUser>()
              .toList();

          for (var user in users) {
            if (user.firstName!
                    .toLowerCase()
                    .contains(filterValue!.toLowerCase()) ||
                user.lastName!
                    .toLowerCase()
                    .contains(filterValue.toLowerCase())) {
            } else {
              toRemove.add(user);
            }
          }

          users.removeWhere((e) => toRemove.contains(e));

          bool pageExists = currentRequestIndex < _allPagedResults.length;

          if (pageExists) {
            _allPagedResults[currentRequestIndex] = users;
          } else {
            _allPagedResults.add(users);
          }
          List<AppUser> allUsers = _allPagedResults.fold<List<AppUser>>(
              [], (initialValue, pageItems) => initialValue..addAll(pageItems));

          streamController!.add(allUsers);

          if (currentRequestIndex == _allPagedResults.length - 1) {
            lastDocument = userSnapshot.docs.last;
          }
        } else {
          hasMore = false;
        }
      });
    }

    Stream<List<AppUser>> listenToUsersRealTime() {
      streamController = StreamController();
      loadUsers();
      streamController?.close();
      return streamController!.stream;
    }

    final data = listenToUsersRealTime();
    return data;
  }
}
