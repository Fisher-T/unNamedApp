import 'dart:io';

import 'package:UnNamedApp/Screens/Account/EditProfile.dart';
import 'package:UnNamedApp/Screens/Chat/ChatListScreen.dart';
import 'package:UnNamedApp/Screens/Contacts/ContactScreen.dart';
import 'package:UnNamedApp/Screens/Contacts/PhoneContactsScreen.dart';
import 'package:UnNamedApp/Screens/Notifications/NotificationsScreen.dart';
import 'package:UnNamedApp/Screens/PreviewUserCard.dart';
import 'package:UnNamedApp/Screens/SearchScreen.dart';
import 'package:UnNamedApp/Utilities/Firebase.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'Widget/Menu.dart';

class Landing extends StatefulWidget {
  final String profileId;
  const Landing({required this.profileId, Key? key}) : super(key: key);

  @override
  _LandingState createState() => _LandingState();
}

class _LandingState extends State<Landing> {
  int _isContactPage = 1; // used for hiding the search function on contact page
  int _currentIndex = 1;
  bool _isVisible = true;

//------------------------------------------------------------------------------
// Page Selects for Android and iOS
//------------------------------------------------------------------------------
  final _pageSelect = [
    PreviewUserCardScreen(firebaseAuth.currentUser!.uid),
    ContactScreen(),
    ChatScreenOne(firebaseAuth.currentUser!.uid),
  ];

//------------------------------------------------------------------------------
// Title Selects for Android and iOS
//------------------------------------------------------------------------------
  final _titleSelect = [
    'Profile',
    'Contacts',
    'Chat',
  ];

//------------------------------------------------------------------------------
// Bottom Navigation Items for Android and iOS
//------------------------------------------------------------------------------
  //TODO: get theme data working for ios
  final _bottomNavItems = [
    BottomNavigationBarItem(
      icon: Platform.isAndroid
          ? Icon(Icons.person_outline)
          : Icon(
              CupertinoIcons.person,
            ),
      activeIcon: Platform.isAndroid
          ? Icon(Icons.person)
          : Icon(
              CupertinoIcons.person_2_fill,
            ),
      label: "Profile",
    ),
    BottomNavigationBarItem(
      icon: Platform.isAndroid
          ? Icon(Icons.group_outlined)
          : Icon(
              CupertinoIcons.person_2,
            ),
      activeIcon: Platform.isAndroid
          ? Icon(Icons.group)
          : Icon(
              CupertinoIcons.person_2_fill,
            ),
      label: "Contacts",
    ),
    BottomNavigationBarItem(
      icon: Platform.isAndroid
          ? Icon(Icons.chat_outlined)
          : Icon(
              CupertinoIcons.chat_bubble_2,
            ),
      activeIcon: Platform.isAndroid
          ? Icon(Icons.chat)
          : Icon(
              CupertinoIcons.chat_bubble_2_fill,
            ),
      label: "Chat",
    ),
  ];

  final _iOSLeadingButton = [
    CupertinoButton(
      child: Text('Edit'),
      onPressed: () => EditProfileScreen(),
    ),
    CupertinoButton(
      child: Icon(CupertinoIcons.person_add_solid),
      onPressed: () => SearchScreen(firebaseAuth.currentUser!.uid),
    ),
  ];

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: Menu(firebaseAuth.currentUser!.uid),
//-------------------------------------------------------------------------
// AppBar
//-------------------------------------------------------------------------
      appBar: AppBar(
        toolbarHeight: 55,
        // TODO: get TypeAheadField working
        title: Text(
          _titleSelect[_currentIndex],
        ),

        actions: [
          IconButton(
            icon: Icon(Icons.phone),
            onPressed: () =>
                // Call the PhoneContacts to print contacts.

                // After it's done, navigate to the PhoneContactsScreen.
                Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => PhoneContactScreen()),
            ),
          ),
          IconButton(
            icon: Icon(Icons.person_add),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => SearchScreen(firebaseAuth.currentUser!.uid),
              ),
            ),
          ),
          IconButton(
            icon: Icon(Icons.notifications),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => NotificationsScreen(),
              ),
            ),
          ),
        ],
      ),

//-------------------------------------------------------------------------
// Body
//-------------------------------------------------------------------------
      body: _pageSelect[_currentIndex],

//-------------------------------------------------------------------------
// Bottom Navigation Bar
//-------------------------------------------------------------------------
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _currentIndex,
        onTap: (index) => {
          setState(() => _currentIndex = index),
          setState(() {
            if (index == _isContactPage) {
              _isVisible = true;
            } else {
              _isVisible = false;
            }
          }),
        },
        items: _bottomNavItems,
      ),
    );
    // : CupertinoTabScaffold(
    //     controller: CupertinoTabController(initialIndex: 1),
    //     tabBar: CupertinoTabBar(
    //       inactiveColor: Theme.of(context).colorScheme.secondary,
    //       activeColor: Theme.of(context).colorScheme.onSecondary,
    //       items: _bottomNavItems,
    //     ),
    //     tabBuilder: (context, index) {
    //       return CupertinoTabView(
    //         builder: (context) {
    //           return CupertinoPageScaffold(
    //               navigationBar: CupertinoNavigationBar(
    //                 // leading: _iOSLeadingButton[index],
    //                 middle: Text(_titleSelect[index]),
    //                 trailing: CupertinoButton(
    //                   child: Icon(
    //                     CupertinoIcons.bell_fill,
    //                     color: Theme.of(context).colorScheme.secondary,
    //                   ),
    //                   onPressed: () => Navigator.of(context).push(
    //                     MaterialPageRoute(
    //                       builder: (_) => NotificationsScreen(),
    //                     ),
    //                   ),
    //                 ),
    //               ),
    //               child: SafeArea(child: _pageSelect[index]));
    //         },
    //       );
    //     },
    //   );
  }
}
