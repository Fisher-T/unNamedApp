// ignore_for_file: prefer_typing_uninitialized_variables

import 'dart:async';
import 'dart:core';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../Landing.dart';
import '../Models/user.dart';
import 'Account/ContactAccountScreen.dart';
import '../Services/UserServices.dart';
import '../Utilities/Firebase.dart';

class SearchScreen extends StatefulWidget {
  final profileId;

  const SearchScreen(this.profileId, {Key? key}) : super(key: key);
  @override
  _SearchScreenState createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  bool isSearching = true;
  bool isLoading = false;
  bool hasMore = true;
  int documentLimit = 15;
  String? filterValue;
  bool initialized = false;

  List<DocumentSnapshot> users = [];
  DocumentSnapshot? lastDocument;
  final List<List<AppUser>> _allPagedResults = [];

  final TextEditingController _searchTextController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  StreamController<List<AppUser>>? streamController;

  UserService userService = UserService();
  late double height;
  late double width;

  AppUser? appUser;

  File? pickedImage;
  bool isUpdatingImage = false;

  bool isProfileOwner() {
    return widget.profileId == currentUserId();
  }

  String? currentUserId() {
    return firebaseAuth.currentUser?.uid;
  }

  void clearImage() {
    setState(() {
      isUpdatingImage = false;
      pickedImage = null;
    });
  }

  @override
  void initState() {
    super.initState();
    _searchTextController.addListener(searchListener);
    updateOnScroll();
  }

  void dispose() {
    streamController?.close();
    super.dispose();
  }

  Stream<List<AppUser>> listenToUsersRealTime() {
    streamController = StreamController();
    loadUsers();
    return streamController!.stream;
  }

  void searchListener() {
    setState(() {
      hasMore = true;
      filterValue = _searchTextController.text;
      updateAll();
    });
  }

  void updateAll() {
    setState(() {
      hasMore = true;
      _allPagedResults.clear();
      lastDocument = null;
    });
    loadUsers();
  }

  updateOnScroll() {
    _scrollController.addListener(() {
      double maxScroll = _scrollController.position.maxScrollExtent;
      double currentScroll = _scrollController.position.pixels;
      double delta = MediaQuery.of(context).size.height * 0.20;
      if (maxScroll - currentScroll <= delta) {
        loadUsers();
      }
    });
  }

  loadUsers() async {
    if (!hasMore) return;

    Query pageUsersQuery = await userService.loadUserQuery(
      filterValue: filterValue,
      lastDocument: lastDocument,
      documentLimit: documentLimit,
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
          if (user.email != firebaseAuth.currentUser?.email) {
            if (user.firstName!
                    .toLowerCase()
                    .contains(filterValue!.toLowerCase()) ||
                user.lastName!
                    .toLowerCase()
                    .contains(filterValue!.toLowerCase())) {
            } else {
              toRemove.add(user);
            }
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

  Widget _buildSearchList() {
    if (!initialized) {
      _searchTextController.clear();
      updateAll();
      initialized = true;
    }
    return StreamBuilder(
      stream: listenToUsersRealTime(),
      builder: (context, AsyncSnapshot<List<AppUser>> snapshot) {
        if (snapshot.hasData) {
          return Column(
            children: List.generate(
              snapshot.data!.length,
              (index) => Column(
                children: [
                  ListTile(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => AccountScreen(
                            snapshot.data![index].id,
                          ),
                        ),
                      );
                    },
                    leading: snapshot.data![index].avatarURL.toString() == ''
                        ? CircleAvatar(
                            radius: 25.0,
                            backgroundImage:
                                AssetImage('assets/Images/default-avatar.png'),
                          )
                        : CircleAvatar(
                            radius: 25.0,
                            backgroundImage: NetworkImage(
                                snapshot.data![index].avatarURL.toString()),
                          ),
                    title: Text(
                        "${snapshot.data![index].firstName!} ${snapshot.data![index].lastName}"),
                    subtitle: Text(
                      snapshot.data![index].companyName!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onPrimary,
                      ),
                    ),
                  ),
                  const Divider(),
                ],
              ),
            ),
          );
        }

        if (snapshot.connectionState == ConnectionState.none) {
          return const Center(child: Text("No Connection"));
        }
        return const Center(child: CircularProgressIndicator.adaptive());
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    height = MediaQuery.of(context).size.height;
    width = MediaQuery.of(context).size.width;
    return Scaffold(
      body: SafeArea(
        child: SizedBox(
          height: height,
          child: Column(
            children: <Widget>[
              _buildAppBar(context),
              Flexible(
                fit: FlexFit.loose,
                child: SingleChildScrollView(
                  controller: _scrollController,
                  child: _buildSearchList(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Container _buildAppBar(BuildContext context) => Container(
        margin: const EdgeInsets.symmetric(horizontal: 15.0),
        height: 60.0,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            isSearching
                ? Expanded(
                    child: SizedBox(
                      height: 40.0,
                      child: TextField(
                        controller: _searchTextController,
                        keyboardType: TextInputType.text,
                        decoration: InputDecoration(
                          filled: true,
                          labelText: "Search users",
                          floatingLabelBehavior: FloatingLabelBehavior.never,
                          labelStyle: const TextStyle(
                              fontFamily: 'Montserrat', color: Colors.white54),
                          contentPadding:
                              const EdgeInsets.symmetric(horizontal: 16.0),
                          hintText: 'John Doe',
                          hintStyle: TextStyle(
                            fontFamily: 'Montserrat',
                            color:
                                Theme.of(context).focusColor.withOpacity(0.2),
                          ),
                          border: const OutlineInputBorder(
                            borderSide: BorderSide(
                              color: Colors.transparent,
                            ),
                            borderRadius: BorderRadius.all(
                              Radius.circular(10.0),
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                              color: Colors.grey.shade500,
                            ),
                            borderRadius: const BorderRadius.all(
                              Radius.circular(10.0),
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                              width: 1.5,
                              color: Colors.grey.shade500,
                            ),
                            borderRadius: const BorderRadius.all(
                              Radius.circular(10.0),
                            ),
                          ),
                        ),
                      ),
                    ),
                  )
                : Text(
                    'News Feed',
                    style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                          fontSize: 21.0,
                        ),
                  ),
            IconButton(
              padding: const EdgeInsets.all(2.0),
              splashRadius: 20.0,
              onPressed: () {
                Navigator.pop(
                  context,
                  MaterialPageRoute(
                    builder: (context) => Landing(
                      profileId: firebaseAuth.currentUser!.uid,
                    ),
                  ),
                );
              },
              icon: Icon(
                Icons.close,
                size: 32,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          ],
        ),
      );
}
