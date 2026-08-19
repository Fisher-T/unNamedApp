import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:UnNamedApp/Screens/Chat/MessageScreen.dart';
import 'package:UnNamedApp/Services/AdService.dart';
import 'package:flutter/material.dart';

import '../../Models/user.dart';
import '../../Services/UserServices.dart';
import '../../Utilities/Firebase.dart';

class ChatScreenOne extends StatefulWidget {
  final String profileId;
  const ChatScreenOne(this.profileId, {Key? key}) : super(key: key);

  @override
  _ChatScreenOneState createState() => _ChatScreenOneState();
}

class _ChatScreenOneState extends State<ChatScreenOne> {
  bool isSearching = false;
  String? myName, myProfilePic, myEmail;
  Stream? usersStream, chatRoomsStream;
  AppUser? appUser;

  final UserService _userService = UserService();

  getCurrentUser() async {
    DocumentSnapshot docSnap =
        await _userService.getUserCollection(widget.profileId);

    setState(() {
      appUser = AppUser.fromSnapshot(docSnap);
    });
    return appUser;
  }

  getMyInfo() async {
    await getCurrentUser();
    myName = appUser!.fullName!;
    myProfilePic = appUser!.avatarURL!;
    myEmail = appUser!.email!;
    setState(() {});
  }

  Widget chatRoomsList() {
    return StreamBuilder<dynamic>(
      stream: chatRoomsStream,
      builder: (context, snapshot) {
        return snapshot.hasData
            ? ListView.builder(
                itemCount: snapshot.data.docs.length,
                shrinkWrap: true,
                itemBuilder: (context, index) {
                  DocumentSnapshot ds = snapshot.data.docs[index];
                  return ChatRoomListTile(
                    ds.id,
                    ds["lastMessage"],
                    ds["lastMessageSendBy"],
                    myEmail!,
                    myName!,
                  );
                },
              )
            : const Center(child: CircularProgressIndicator.adaptive());
      },
    );
  }

  String? currentUserId() {
    return firebaseAuth.currentUser!.uid;
  }

  getChatRooms() async {
    await getCurrentUser();
    chatRoomsStream = await UserService().getChatRooms(appUser!.email!);
    setState(() {});
  }

  onScreenLoaded() async {
    await getMyInfo();
    await getChatRooms();
  }

  @override
  void initState() {
    onScreenLoaded();
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 8.0,
          vertical: 12.0,
        ),
        child: Stack(
          children: [
            SingleChildScrollView(
              child: Column(
                children: [
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      children: [
                        Padding(
                          padding: EdgeInsets.only(
                            top: 20,
                          ),
                        ),
                        chatRoomsList()
                      ],
                    ),
                  ),
                ],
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

class ChatRoomListTile extends StatefulWidget {
  final String chatRoomId, lastMessage, lastMessageSendBy, myEmail, myName;
  const ChatRoomListTile(this.chatRoomId, this.lastMessage,
      this.lastMessageSendBy, this.myEmail, this.myName,
      {Key? key})
      : super(key: key);

  @override
  _ChatRoomListTileState createState() => _ChatRoomListTileState();
}

class _ChatRoomListTileState extends State<ChatRoomListTile> {
  String? avatarURL, fullName, email, contactEmail, lastMessageSendBy;

  getThisUserInfo() async {
    contactEmail =
        widget.chatRoomId.replaceAll(widget.myEmail, "").replaceAll("_", "");
    QuerySnapshot querySnapshot =
        await UserService().getContactInfo(contactEmail!);
    fullName = "${querySnapshot.docs[0]["fullName"]}";
    email = "${querySnapshot.docs[0]["email"]}";
    avatarURL = "${querySnapshot.docs[0]["avatarURL"]}";
    setState(() {});
  }

  whenScreenLoaded() async {
    await getThisUserInfo();
  }

  @override
  void initState() {
    whenScreenLoaded();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    if (email == contactEmail) {
      return GestureDetector(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => MessageScreen(
                fullName!,
                firebaseAuth.currentUser!.uid,
                widget.chatRoomId,
              ),
            ),
          );
        },
        child: Container(
          margin: const EdgeInsets.all(6),
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15.0),
            color: Theme.of(context).cardColor,
            boxShadow: const [
              BoxShadow(
                color: Colors.black26,
                blurRadius: 10.0,
                offset: Offset(20.0, 20.0),
              ),
            ],
          ),
          child: Row(
            children: [
              //----------------------------------------------------------------
              // Avatar Picture
              //----------------------------------------------------------------
              CircleAvatar(
                radius: 28.0,
                backgroundImage: NetworkImage(
                  avatarURL.toString(),
                ),
              ),
              const SizedBox(width: 12),
              Container(
                width: MediaQuery.of(context).size.width * 0.6,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    //----------------------------------------------------------
                    // Name
                    //----------------------------------------------------------
                    FittedBox(
                      fit: BoxFit.contain,
                      child: Text(
                        fullName!,
                        textScaleFactor: 1.6,
                        style: Theme.of(context)
                            .textTheme
                            .headlineSmall!
                            .copyWith(
                                color: Theme.of(context).colorScheme.secondary),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        Visibility(
                          visible: widget.lastMessageSendBy == widget.myName,
                          child: Padding(
                            padding: const EdgeInsets.only(right: 4.0),
                            child: Text(
                              'You:',
                              textScaleFactor: 0.9,
                              maxLines: 1,
                              softWrap: false,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium!
                                  .copyWith(
                                      fontWeight: FontWeight.bold,
                                      fontStyle: FontStyle.italic),
                            ),
                          ),
                        ),
                        //------------------------------------------------------
                        // Text Message
                        //------------------------------------------------------
                        Expanded(
                          child: Text(
                            widget.lastMessage,
                            textScaleFactor: 0.8,
                            maxLines: 1,
                            softWrap: false,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              )
            ],
          ),
        ),
      );
    } else {
      return const Center(child: CircularProgressIndicator.adaptive());
    }
  }
}
