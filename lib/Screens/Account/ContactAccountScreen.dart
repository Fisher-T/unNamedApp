import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:UnNamedApp/Services/ContactService.dart';
import 'package:flutter/material.dart';

import '../../Models/user.dart';
import '../../Utilities/CommonUtils.dart';
import '../../Utilities/Firebase.dart';
import '../../Widget/UserCard.dart';

class AccountScreen extends StatefulWidget {
  final dynamic profileId;
  const AccountScreen(this.profileId, {Key? key}) : super(key: key);

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  AppUser? appUser;
  final ContactsService _contactsService = ContactsService();

  bool isFriend = false;
  bool hasSentRequest = false;
  bool hasReceivedRequest = false;

  @override
  void initState() {
    super.initState();
    checkIfFriends();
    checkIfRequestSent();
    checkIfRequestReceived();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        actions: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              hasReceivedRequest
                  ? _buildRespondButtons()
                  : _buildFriendEditUpdateButton(),
            ],
          ),
        ],
      ),
      body: StreamBuilder(
        stream: usersRef.doc(widget.profileId).snapshots(),
        builder: (context, AsyncSnapshot<DocumentSnapshot> snapshot) {
          if (snapshot.hasData) {
            appUser = AppUser.fromMap(
              snapshot.data!.data() as Map<String, dynamic>,
            );

            return Center(
              child: UserCard(
                id: "${appUser!.userId}",
                fullname: "${appUser!.fullName}",
                firstname: "${appUser!.firstName}",
                lastname: "${appUser!.lastName}",
                position: "${appUser!.position}",
                company: "${appUser!.companyName}",
                mobileNumber: "${appUser!.mobileNumber}",
                workNumber: "${appUser!.workNumber}",
                email: "${appUser!.email}",
                profilePicture: "${appUser!.avatarURL}",
                backgroundImage: "${appUser!.backgroundImage}",
                companyPicture: "${appUser!.companyLogo}",
              ),
            );
          }
          return SizedBox(
            height: MediaQuery.of(context).size.height * 0.6,
            child: const Center(
              child: CircularProgressIndicator.adaptive(),
            ),
          );
        },
      ),
    );
  }

  void checkIfFriends() async {
    await _contactsService.checkIfContacts(widget.profileId).then((result) {
      setState(() {
        isFriend = result;
      });
    });
  }

  void checkIfRequestSent() async {
    await _contactsService.checkIfRequestSent(widget.profileId).then((result) {
      setState(() {
        hasSentRequest = result;
      });
    });
  }

  void checkIfRequestReceived() async {
    await _contactsService
        .checkIfRequestReceived(widget.profileId)
        .then((result) {
      setState(() {
        hasReceivedRequest = result;
      });
    });
  }

  void handleSendRequest() async {
    await _contactsService.handleSendRequest(widget.profileId).then((result) {
      if (result) {
        setState(() {
          hasSentRequest = result;
        });
        CommonUtils.showSnackBar(context, "Contact request sent");
      } else {
        CommonUtils.showSnackBar(context, "Something went wrong", error: true);
      }
    });
  }

  void handleAcceptRequest() async {
    await _contactsService.handleAcceptRequest(widget.profileId).then((result) {
      if (result) {
        setState(() {
          hasReceivedRequest = !result;
          isFriend = result;
        });
        CommonUtils.showSnackBar(context, "Contact request accepted");
      } else {
        CommonUtils.showSnackBar(context, "Something went wrong", error: true);
      }
    });
  }

  void handleCancelRequest() async {
    await _contactsService.handleCancelRequest(widget.profileId).then((result) {
      if (result) {
        setState(() {
          hasSentRequest = !result;
        });
        CommonUtils.showSnackBar(context, "Contact Request Cancelled");
      } else {
        CommonUtils.showSnackBar(context, "Something went wrong", error: true);
      }
    });
  }

  void handleUnfriend() async {
    await _contactsService.handleRemoveContact(widget.profileId).then((result) {
      if (result) {
        setState(() {
          isFriend = !result;
        });
        CommonUtils.showSnackBar(context, "Remove Contact Complete");
      } else {
        CommonUtils.showSnackBar(context, "Something went wrong", error: true);
      }
    });
  }

  void handleRejectRequest() async {
    await _contactsService.handleRejectRequest(widget.profileId).then((result) {
      if (result) {
        setState(() {
          hasReceivedRequest = !result;
        });
        CommonUtils.showSnackBar(context, "Contact request rejected");
      } else {
        CommonUtils.showSnackBar(context, "Something went wrong", error: true);
      }
    });
  }

  Widget _buildFriendEditUpdateButton() {
    if (isFriend) {
      return TextButton.icon(
        onPressed: handleUnfriend,
        icon: Icon(
          Icons.group_off,
          color: Colors.redAccent,
          size: 20.0,
        ),
        label: Text(
          "Remove Contact",
          style: TextStyle(
            color: Colors.redAccent,
            fontSize: 16.0,
          ),
        ),
      );
    } else if (hasSentRequest) {
      return TextButton.icon(
        onPressed: handleCancelRequest,
        icon: Icon(
          Icons.close,
          color: Colors.redAccent,
          size: 20.0,
        ),
        label: Text(
          "Cancel Request",
          style: TextStyle(
            color: Colors.redAccent,
            fontSize: 16.0,
          ),
        ),
      );
    } else {
      return TextButton.icon(
        onPressed: handleSendRequest,
        icon: Icon(
          Icons.person_add_alt_1,
          color: Theme.of(context).colorScheme.secondary,
          size: 20.0,
        ),
        label: Text(
          "Add Friend",
          style: TextStyle(
            color: Theme.of(context).colorScheme.secondary,
            fontSize: 16.0,
          ),
        ),
      );
    }
  }

  Widget _buildRespondButtons() {
    return Row(
      children: [
        TextButton.icon(
          onPressed: handleAcceptRequest,
          icon: Icon(
            Icons.check,
            color: Theme.of(context).colorScheme.onSecondary,
            size: 20.0,
          ),
          label: Text(
            "Accept",
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSecondary,
              fontSize: 16.0,
            ),
          ),
        ),
        const SizedBox(width: 10.0),
        TextButton.icon(
          onPressed: handleRejectRequest,
          icon: Icon(
            Icons.close,
            color: Colors.redAccent,
            size: 20.0,
          ),
          label: Text(
            "Reject",
            style: TextStyle(
              color: Colors.redAccent,
              fontSize: 16.0,
            ),
          ),
        ),
      ],
    );
  }
}
