import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../Models/user.dart';
import '../Utilities/Firebase.dart';
import '../Widget/UserCard.dart';

class PreviewUserCardScreen extends StatefulWidget {
  final dynamic profileId;

  const PreviewUserCardScreen(this.profileId, {Key? key}) : super(key: key);

  @override
  State<PreviewUserCardScreen> createState() => _PreviewUserCardScreenState();
}

class _PreviewUserCardScreenState extends State<PreviewUserCardScreen> {
  AppUser? appUser;
  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: usersRef.doc(widget.profileId).snapshots(),
      builder: (context, AsyncSnapshot<DocumentSnapshot> snapshot) {
        if (snapshot.hasData) {
          appUser = AppUser.fromMap(
            snapshot.data!.data() as Map<String, dynamic>,
          );
          return SafeArea(
            child: Scaffold(
              body: UserCard(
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
    );
  }
}
