import 'package:cloud_firestore/cloud_firestore.dart';

import '../Models/user.dart';
import '../Utilities/Firebase.dart';

class ContactsService {
  String? currentUserId() {
    return firebaseAuth.currentUser?.uid;
  }

  Future<AppUser> getCurrentUser() async {
    DocumentSnapshot doc = await usersRef.doc(currentUserId()).get();
    AppUser currentUser = AppUser.fromMap(
      doc.data() as Map<String, dynamic>,
      docId: doc.id,
    );

    return currentUser;
  }

  Future<bool> checkIfContacts(String profileId) async {
    DocumentSnapshot doc = await contactsRef
        .doc(currentUserId())
        .collection('Contacts')
        .doc(profileId)
        .get();

    return doc.exists;
  }

  Future<String?> getUserEmail(String id) async {
    DocumentSnapshot doc = await usersRef.doc(id).get();
    AppUser currentUser = AppUser.fromMap(
      doc.data() as Map<String, dynamic>,
      docId: doc.id,
    );

    return currentUser.email;
  }

  //NOT CURRENTLY IN USE
  Future<String?> getUserName(String id) async {
    DocumentSnapshot doc = await usersRef.doc(id).get();
    AppUser currentUser = AppUser.fromMap(
      doc.data() as Map<String, dynamic>,
      docId: doc.id,
    );

    return currentUser.firstName;
  }

  Future<bool> checkIfRequestSent(String profileId) async {
    DocumentSnapshot doc = await contactRequestsRef
        .doc(currentUserId())
        .collection('sent')
        .doc(profileId)
        .get();

    return doc.exists;
  }

  Future<bool> checkIfRequestReceived(String profileId) async {
    DocumentSnapshot doc = await contactRequestsRef
        .doc(profileId)
        .collection('sent')
        .doc(currentUserId())
        .get();

    return doc.exists;
  }

  Future<bool> handleSendRequest(String profileId) async {
    DocumentSnapshot doc = await usersRef.doc(currentUserId()).get();

    AppUser appUser = AppUser.fromMap(
      doc.data() as Map<String, dynamic>,
      docId: doc.id,
    );

    bool request = await createContactRequest(profileId);

    if (request) {
      return await notificationsRef
          .doc(profileId)
          .collection('Notifications')
          .doc(currentUserId())
          .set({
            "type": "contactRequestSent",
            "ownerId": profileId,
            "fullName": "${appUser.firstName} ${appUser.lastName}",
            "userId": appUser.id,
            "avatarURL": appUser.avatarURL,
            "createdAt": DateTime.now(),
          })
          .then((value) => true)
          .catchError((error) {
            return false;
          });
    }
    return false;
  }

  Future<bool> handleAcceptRequest(String profileId) async {
    AppUser currentUser = await getCurrentUser();

    return await createContacts(currentUserId().toString(), profileId)
        .then((value) async {
      return await createContacts(profileId, currentUserId().toString())
          .then((value) async {
        return await deleteContactRequest(
          profileId,
          currentUserId().toString(),
        ).then((value) async {
          return await notificationsRef
              .doc(profileId)
              .collection('Notifications')
              .doc(currentUserId())
              .set({
            "type": "contactRequestAccepted",
            "ownerId": profileId,
            "fullName": "${currentUser.fullName}",
            "userId": currentUser.id,
            "avatarURL": currentUser.avatarURL,
            "createdAt": DateTime.now(),
          }).then((value) => true);
        }).catchError((error) {
          return false;
        });
      });
    });
  }

  Future<bool> handleCancelRequest(String profileId) async {
    bool result = await deleteContactRequest(
      currentUserId().toString(),
      profileId,
    );

    if (result) {
      return await notificationsRef
          .doc(profileId)
          .collection('Notifications')
          .doc(currentUserId())
          .delete()
          .then((value) => true)
          .catchError((error) {
        return false;
      });
    }

    return false;
  }

  Future<bool> handleRemoveContact(String profileId) async {
    bool hasDelete1 = await deleteContacts(
      currentUserId().toString(),
      profileId,
    );
    bool hasDelete2 = await deleteContacts(
      profileId,
      currentUserId().toString(),
    );

    if (hasDelete1 && hasDelete2) {
      return await notificationsRef
          .doc(profileId)
          .collection('Notifications')
          .doc(currentUserId())
          .delete()
          .then((value) => true)
          .catchError((error) {
        return false;
      });
    }

    return false;
  }

  Future<bool> handleRejectRequest(String profileId) async {
    return await deleteContactRequest(profileId, currentUserId().toString());
  }

  Future<bool> createContactRequest(String profileId) async {
    return await contactRequestsRef
        .doc(currentUserId())
        .collection('sent')
        .doc(profileId)
        .set({
          "toUserId": profileId,
          "fromUserId": currentUserId(),
          "createdAt": DateTime.now(),
        })
        .then((value) => true)
        .catchError((error) {
          return false;
        });
  }

  Future<bool> deleteContactRequest(String fromUser, String toUser) async {
    return await contactRequestsRef
        .doc(fromUser)
        .collection('sent')
        .doc(toUser)
        .delete()
        .then((value) => true)
        .catchError((error) {
      return false;
    });
  }

  //Handles creation of contacts through swipe feature
  Future<bool> createContacts(String user1, String user2) async {
    return await contactsRef
        .doc(user1)
        .collection('Contacts')
        .doc(user2)
        .set({
          "createdAt": DateTime.now(),
        })
        .then((value) => true)
        .catchError((error) {
          return false;
        });
  }

  //Handles deletion of contacts through swipe feature
  Future<bool> deleteContacts(String fromUser, String toUser) async {
    return await contactsRef
        .doc(fromUser)
        .collection('Contacts')
        .doc(toUser)
        .delete()
        .then((value) => true)
        .catchError((error) {
      return false;
    });
  }

  Future<Query> loadContactsList(
    String userId, {
    DocumentSnapshot? lastDocument,
    int documentLimit = 20,
  }) async {
    Query contactsQuery =
        contactsRef.doc(userId).collection('Contacts').limit(documentLimit);

    // check for pagination
    if (lastDocument == null) {
      return contactsQuery;
    } else {
      return contactsRef
          .doc(userId)
          .collection('Contacts')
          .limit(documentLimit)
          .startAfterDocument(lastDocument);
    }
  }


}
