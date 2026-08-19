import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../Utilities/Firebase.dart';

class NotesService extends ChangeNotifier {
  // TODO: needs fixing to get working
Future<bool> updateNotes(String userId, String note) async {
  try {
    String auth = firebaseAuth.currentUser!.uid.toString();
    print('zz/ Current User: $auth');
    print('zz/ Saving to: $userId');
    print('zz/ Note: $note');
    
    // Define the data you want to update in the document
    Map<String, dynamic> userNotes = {
      'currentUser': auth,
      'user': userId,
      'note': note,
    };
    
    // Get a reference to the document you want to update
    DocumentReference userDocument = notesRef.doc(auth + userId); // Use 'notes' as the document ID

    // Use the `set` method to update the document with new data
    await userDocument.set(userNotes, SetOptions(merge: true));

    notifyListeners();
    return true;
  } catch (error) {
    print('Error updating notes: $error');
    return false;
  }
}


    
}

  //IDK IF THIS WORKS YET  //THIS IS BROKEN TRY AND FIX IT
                       

