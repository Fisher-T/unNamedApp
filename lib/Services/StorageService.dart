import 'dart:io';

import 'package:firebase_storage/firebase_storage.dart';

import '../Utilities/Firebase.dart';

class StorageService {
  Future<String> uploadAccountImage(Reference ref, File file,
      {String? userId}) async {
    String id = userId ?? uuid.v4();

    Reference storageReference = ref.child("$id.png");
    UploadTask uploadTask = storageReference.putFile(
        file, SettableMetadata(contentType: 'image/png'));
    await uploadTask.whenComplete(() => null);

    String fileUrl = await storageReference.getDownloadURL();
    return fileUrl;
  }

//TODO: Look into to see if can be handled by one function
  Future<String> uploadCompanyLogo(Reference ref, File file,
      {String? userId}) async {
    String id = userId ?? uuid.v4();

    Reference storageReference = ref.child("$id.png");
    UploadTask uploadTask = storageReference.putFile(
        file, SettableMetadata(contentType: 'image/png'));
    await uploadTask.whenComplete(() => null);

    String fileUrl = await storageReference.getDownloadURL();
    return fileUrl;
  }

  Future<String> uploadBackgroundImage(Reference ref, File file,
      {String? userId}) async {
    String id = userId ?? uuid.v4();

    Reference storageReference = ref.child("$id.png");
    UploadTask uploadTask = storageReference.putFile(
        file, SettableMetadata(contentType: 'image/png'));
    await uploadTask.whenComplete(() => null);

    String fileUrl = await storageReference.getDownloadURL();
    return fileUrl;
  }

  Future<String> uploadPostImage(Reference ref, File file, String postId,
      {String? userId}) async {
    String id = postId;

    Reference storageReference = ref.child("$id.png");
    UploadTask uploadTask = storageReference.putFile(
        file, SettableMetadata(contentType: 'image/png'));
    await uploadTask.whenComplete(() => null);

    String fileUrl = await storageReference.getDownloadURL();
    return fileUrl;
  }
}
