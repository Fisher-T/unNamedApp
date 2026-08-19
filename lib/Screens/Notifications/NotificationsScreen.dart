import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../Components/notification_stream_wrapper.dart';
import '../../Models/notification.dart';
import '../../Utilities/Firebase.dart';
import 'NotificationItems.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({Key? key}) : super(key: key);

  @override
  _NotificationsScreenState createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  String? currentUserId() {
    return firebaseAuth.currentUser?.uid;
  }

  getActivities() {
    return ActivityStreamWrapper(
      shrinkWrap: true,
      padding: const EdgeInsets.symmetric(horizontal: 10.0),
      stream: notificationsRef
          .doc(currentUserId())
          .collection('Notifications')
          .orderBy('createdAt', descending: true)
          .limit(30)
          .snapshots(),
      physics: const NeverScrollableScrollPhysics(),
      itemBuilder: (_, DocumentSnapshot snapshot) {
        NotificationsModel activities = NotificationsModel.fromJson(
            snapshot.data() as Map<String, dynamic>);
        return NotificationItems(
          activity: activities,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Notifications',
          style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                fontSize: 21.0,
              ),
        ),
      ),
      body: ListView(
        children: [
          getActivities(),
        ],
      ),
    );
  }
}
