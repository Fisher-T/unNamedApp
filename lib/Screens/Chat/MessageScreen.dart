import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:UnNamedApp/Services/AdService.dart';
import 'package:flutter/material.dart';
import 'package:random_string/random_string.dart';

import '../../Models/user.dart';
import '../../Services/UserServices.dart';

class MessageScreen extends StatefulWidget {
  final chatRoomId;
  final String name;
  final String profileId;
  const MessageScreen(this.name, this.profileId, this.chatRoomId, {Key? key})
      : super(key: key);

  @override
  _MessageScreenState createState() => _MessageScreenState();
}

class _MessageScreenState extends State<MessageScreen> {
  String? chatRoomId;
  String messageId = "";
  String? myName, myProfilePic, myEmail;
  Stream? messageStream;

  TextEditingController messageTextEditingController = TextEditingController();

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
    myName = appUser!.fullName;
    myProfilePic = appUser!.avatarURL;
    myEmail = appUser!.email;
    chatRoomId = widget.chatRoomId;
    // chatRoomId = getChatRoomIdByNames(myName!, widget.name);
  }

  getChatRoomIdByNames(String a, String b) {
    if (a.substring(0, 1).codeUnitAt(0) > b.substring(0, 1).codeUnitAt(0)) {
      return "$b\_$a";
    } else {
      return "$a\_$b";
    }
  }

  addMessage(bool sendClicked) {
    if (messageTextEditingController.text != "") {
      String message = _enteredMessage;

      var lastMessageTs = DateTime.now();

      Map<String, dynamic> messageInfoMap = {
        "message": message,
        "sendBy": myName,
        "timestamp": lastMessageTs,
        "avatarURL": myProfilePic
      };

      if (messageId == "") {
        messageId = randomAlphaNumeric(12);
      }

      UserService()
          .addMessage(chatRoomId, messageId, messageInfoMap)
          .then((value) {
        Map<String, dynamic> lastMessageInfoMap = {
          "lastMessage": message,
          "lastMessageSendTs": lastMessageTs,
          "lastMessageSendBy": myName
        };

        UserService().updateLastMessageSend(
          chatRoomId,
          lastMessageInfoMap,
        );

        if (sendClicked) {
          // Removes the text in the message input field
          messageTextEditingController.text = "";

          // Makes the message id blank to get regenerated on next message sent
          messageId = "";
        }
      });
    }
  }

  //----------------------------------------------------------------------------
  // Creates the Design for the text bubbles
  //----------------------------------------------------------------------------
  Widget chatMessageTile(String message, bool sendByMe) {
    return Row(
      mainAxisAlignment:
          sendByMe ? MainAxisAlignment.end : MainAxisAlignment.start,
      children: [
        Container(
          decoration: BoxDecoration(
            color: sendByMe
                ? Theme.of(context).colorScheme.onSecondary
                : Theme.of(context).colorScheme.primary,
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(12),
              topRight: const Radius.circular(12),
              bottomLeft: !sendByMe
                  ? const Radius.circular(0)
                  : const Radius.circular(12),
              bottomRight: sendByMe
                  ? const Radius.circular(0)
                  : const Radius.circular(12),
            ),
          ),
          width: MediaQuery.of(context).size.width * 0.55,
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
          margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
          child: Text(
            message,
            style: sendByMe
                ? Theme.of(context).textTheme.bodyLarge!.copyWith(
                      color: Colors.white,
                    )
                : Theme.of(context).textTheme.bodyLarge,
          ),
        ),
      ],
    );
  }

  //----------------------------------------------------------------------------
  // Retrives the text messages between the users from the Firebase server
  //----------------------------------------------------------------------------
  Widget chatMessages() {
    return StreamBuilder<dynamic>(
      stream: messageStream,
      builder: (context, snapshot) {
        return snapshot.hasData
            ? ListView.builder(
                padding: const EdgeInsets.only(bottom: 75, top: 16),
                itemCount: snapshot.data.docs.length,
                reverse: true,
                itemBuilder: (context, index) {
                  DocumentSnapshot ds = snapshot.data.docs[index];
                  return chatMessageTile(ds["message"], myName == ds["sendBy"]);
                })
            : const Center(child: CircularProgressIndicator.adaptive());
      },
    );
  }

  getAndSetMessages() async {
    messageStream = await UserService().getChatRoomMessages(chatRoomId);
    setState(() {});
  }

  doThisOnLaunch() async {
    await getMyInfo();
    await getAndSetMessages();
  }

  @override
  void initState() {
    doThisOnLaunch();
    super.initState();
  }

  var _enteredMessage = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.name)),
      body: Stack(
        children: [
          chatMessages(),
          Container(
            alignment: Alignment.bottomCenter,
            child: Container(
              color: Theme.of(context).colorScheme.onPrimary,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              //----------------------------------------------------------------
              // TextField for sending messages
              //----------------------------------------------------------------
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: messageTextEditingController,
                      onChanged: (value) {
                        setState(() {
                          _enteredMessage = value;
                        });
                      },
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.secondary,
                      ),
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        hintText: "Type a Message",
                        hintStyle: TextStyle(
                          color: Theme.of(context)
                              .colorScheme
                              .secondary
                              .withOpacity(0.6),
                        ),
                      ),
                    ),
                  ),
                  //------------------------------------------------------------
                  // Send Button
                  //------------------------------------------------------------
                  IconButton(
                    color: Theme.of(context).colorScheme.onSecondary,
                    icon: const Icon(
                      Icons.send,
                    ),
                    onPressed: messageTextEditingController.text.trim().isEmpty
                        ? null
                        : () async {
                            FocusScope.of(context).unfocus();
                            addMessage(true);
                            messageTextEditingController.clear();
                            messageTextEditingController.text = '';
                            setState(() {});
                          },
                  ),
                ],
              ),
            ),
          ),
          // Align(
          //   alignment: Alignment.topCenter,
          //   child: AdService().displayAds(),
          // ),
        ],
      ),
    );
  }
}
