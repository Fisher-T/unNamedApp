import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:uuid/uuid.dart';

import '../Models/user.dart';

FirebaseAuth firebaseAuth = FirebaseAuth.instance;
FirebaseFirestore firestore = FirebaseFirestore.instance;
FirebaseStorage storage = FirebaseStorage.instance;

const Uuid uuid = Uuid();
AppUser? currentUser;
DateTime timestamp = DateTime.now();

// Collection refs
CollectionReference systemRef = firestore.collection('System');
CollectionReference usersRef = firestore.collection('Users');
CollectionReference notificationsRef = firestore.collection('Notifications');
CollectionReference contactRequestsRef =
    firestore.collection('ContactRequests');
CollectionReference contactsRef = firestore.collection('Contacts');
CollectionReference postsRef = firestore.collection('Posts');
CollectionReference messageRef = firestore.collection("Message");
CollectionReference commentsRef = firestore.collection('Comments');
CollectionReference timelineRef = firestore.collection('Timeline');
CollectionReference notesRef = firestore.collection('Notes');

// Storage refs
Reference logoStorage = storage.ref().child('Company Logos');
Reference backgroundStorage = storage.ref().child('User Backgrounds');
Reference avatarStorage = storage.ref().child('Avatars');
Reference postsStorage = storage.ref().child('Posts');
