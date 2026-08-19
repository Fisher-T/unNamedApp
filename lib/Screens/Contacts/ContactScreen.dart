import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:UnNamedApp/Services/AdService.dart';
import 'package:flutter/material.dart';
import '../../Models/user.dart';
import '../../Services/ContactService.dart';
import '../../Services/UserServices.dart';
import '../../Utilities/Firebase.dart';
import 'ContactListDesign.dart';

class ContactScreen extends StatefulWidget {
  const ContactScreen({Key? key}) : super(key: key);

  @override
  _ContactScreenState createState() => _ContactScreenState();
}

class _ContactScreenState extends State<ContactScreen> {
  bool isSearching = false;
  bool isLoading = false;
  bool hasMore = true;
  int documentLimit = 15;

  List<DocumentSnapshot> users = [];
  DocumentSnapshot? lastDocument;
  final List<List<AppUser>> _allPagedResults = [];

  final ScrollController _scrollController = ScrollController();
  StreamController<List<AppUser>>? streamController;

  ContactsService contactsService = ContactsService();
  UserService userService = UserService();

  @override
  void initState() {
    super.initState();
    updateOnScroll();
  }

  @override
  void dispose() {
    streamController?.close();
    super.dispose();
  }

  String? currentUserId() {
    return firebaseAuth.currentUser?.uid;
  }

  Stream<List<AppUser>> listenToUsersRealTime() {
    streamController = StreamController();
    loadUsers();
    return streamController!.stream;
  }

  void updateOnScroll() {
    _scrollController.addListener(() {
      double maxScroll = _scrollController.position.maxScrollExtent;
      double currentScroll = _scrollController.position.pixels;
      double delta = MediaQuery.of(context).size.height * 0.20;
      if (maxScroll - currentScroll <= delta) {
        loadUsers();
      }
    });
  }

  void loadUsers() async {
    if (!hasMore) return;

    Query pageUsersQuery = await contactsService.loadContactsList(
      currentUserId().toString(),
      lastDocument: lastDocument,
      documentLimit: documentLimit,
    );

    int currentRequestIndex = _allPagedResults.length;

    pageUsersQuery.snapshots().listen((userSnapshot) {
      if (userSnapshot.docs.isNotEmpty) {
        List<AppUser>? users;

        users = userSnapshot.docs
            .map(
              (snapshot) => AppUser.fromMap(
                  snapshot.data() as Map<String, dynamic>,
                  docId: snapshot.id),
            )
            .cast<AppUser>()
            .toList();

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 8.0,
          vertical: 12.0,
        ),
        child: Stack(
          children: [
            SingleChildScrollView(
              controller: _scrollController,
              child: StreamBuilder(
                stream: listenToUsersRealTime(),
                builder: (context, AsyncSnapshot snapshot) {
                  if (snapshot.hasData) {
                    return Column(
                      children: List.generate(
                        snapshot.data!.length,
                        (index) => ContactTile(snapshot.data[index].id),
                      ),
                    );
                  } else {
                    return SizedBox(
                      height: 100.0,
                      child: Center(
                        child: Text(
                          "No contacts in list",
                          style: Theme.of(context).textTheme.displaySmall,
                        ),
                      ),
                    );
                  }
                },
              ),
            ),
            // Align(
            //   alignment: Alignment.bottomCenter,
            //   child: AdService().displayAds(),
            // ),
          ],
        ),
      ),
    );
  }
}
