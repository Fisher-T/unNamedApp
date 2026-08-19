const functions = require("firebase-functions");
const admin = require('firebase-admin');
const { user } = require("firebase-functions/v1/auth");
const { info } = require("firebase-functions/logger");
admin.initializeApp();

// // Create and Deploy Your First Cloud Functions
// // https://firebase.google.com/docs/functions/write-firebase-functions
//
// exports.helloWorld = functions.https.onRequest((request, response) => {
//   functions.logger.info("Hello logs!", {structuredData: true});
//   response.send("Hello from Firebase!");
// });
exports.onCreateFriend = functions.firestore
    .document("/Contacts/{userId}/Contacts/{friendId}")
    .onCreate(async (snapshot, context) => {
        console.log("Contact Created", snapshot.data());
        const userId = context.params.userId;
        const friendId = context.params.friendId;

        // 1) Get friended users posts
        const contactedUserPostsRef = admin
            .firestore()
            .collection('Posts')
            .doc(userId)
            .collection('userPosts');

        // 2) Get friended users timeline
        const timelinePostsRef = admin
            .firestore()
            .collection('timeline')
            .doc(friendId)
            .collection('timelinePosts');

        // 3) Get friended users posts
        const querySnapshot = await contactedUserPostsRef.get();

        // 4) Add each user post to friend user timeline
        querySnapshot.forEach(doc => {
            if (doc.exists) {
                const postId = doc.id;
                const postData = doc.data();
                timelinePostsRef.doc(postId).set(postData);
            }
        })
    });

exports.onDeleteFriend = functions.firestore
    .document("/Contacts/{userId}/Contacts/{friendId}")
    .onDelete(async (snapshot, context) => {
        console.log("Contact Deleted", snapshot.id);

        const userId = context.params.userId;
        const friendId = context.params.friendId;

        const timelinePostsRef = admin
            .firestore()
            .collection('timeline')
            .doc(friendId)
            .collection('timelinePosts')
            .where("userId", "==", userId);

        const querySnapshot = await timelinePostsRef.get();
        querySnapshot.forEach(doc => {
            if (doc.exists) {
                doc.ref.delete();
            }
        })
    });

//When post is created, we want to add post to timeline of each friend of poster
exports.onCreatePost = functions.firestore
    .document("/Posts/{userId}/userPosts/{id}")
    .onCreate(async (snapshot, context) => {
        const postCreated = snapshot.data();
        const userId = context.params.userId;
        const id = context.params.id;

        // 1) Get all the friends of the user who made the post
        const contactsRef = admin.firestore()
            .collection('Contacts')
            .doc(userId)
            .collection('Contacts');

        const querySnapshot = await contactsRef.get();
        //Add new post to each friends timeline
        querySnapshot.forEach(doc => {
            const contactId = doc.id

            admin
                .firestore()
                .collection('timeline')
                .doc(contactId)
                .collection('timelinePosts')
                .doc(id)
                .set(postCreated);
        });
    });

//Updates all friends timeline when a user updates a post. (Updating not added yet)
exports.onUpdatePost = functions.firestore
    .document("/Posts/{userId}/userPosts/{id}")
    .onUpdate(async (change, context) => {
        const postUpdated = change.after.data();
        const userId = context.params.userId;
        const id = context.params.id;

        const contactsRef = admin.firestore()
            .collection('Contacts')
            .doc(userId)
            .collection('Contacts');

        const querySnapshot = await userFriendsRef.get();
        //Update each post in each friends timeline
        querySnapshot.forEach(doc => {
            const contactId = doc.id

            admin
                .firestore()
                .collection('timeline')
                .doc(contactId)
                .collection('timelinePosts')
                .doc(id)
                .get().then(doc => {
                    if (doc.exists) {
                        doc.ref.update(postUpdated)
                    }
                });
        });
    });
//Updates all friends timeline when a user deletes a post.
exports.onDeletePost = functions.firestore
    .document("/Posts/{userId}/UserPosts/{id}")
    .onDelete(async (snapshot, context) => {

        const userId = context.params.userId;
        const id = context.params.id;

        const userFriendsRef = admin.firestore()
            .collection('Contacts')
            .doc(userId)
            .collection('Contacts');

        const querySnapshot = await userFriendsRef.get();
        //Delete each post in each friends timeline
        querySnapshot.forEach(doc => {
            const friendId = doc.id

            admin
                .firestore()
                .collection('timeline')
                .doc(friendId)
                .collection('timelinePosts')
                .doc(id)
                .get().then(doc => {
                    if (doc.exists) {
                        doc.ref.delete();
                    }
                });
        });
    });
//Updates the users timeline itself when they add their own post.
exports.onUpdateUserTL = functions.firestore
    .document("/Posts/{userId}/UserPosts/{id}")
    .onCreate(async (snapshot, context) => {
        const postCreated = snapshot.data();
        const userId = context.params.userId;
        const id = context.params.id;

        admin
            .firestore()
            .collection('timeline')
            .doc(userId)
            .collection('timelinePosts')
            .doc(id)
            .set(postCreated);
    });
//Updates the users timeline itself when they delete their own post.
exports.onUpdateUserTLDeletePost = functions.firestore
    .document("/Posts/{userId}/UserPosts/{id}")
    .onDelete(async (snapshot, context) => {
        const userId = context.params.userId;
        const id = context.params.id;
        admin
            .firestore()
            .collection('timeline')
            .doc(userId)
            .collection('timelinePosts')
            .doc(id)
            .get().then(doc => {
                if (doc.exists) {
                    doc.ref.delete();
                }
            });
    });

exports.onChatNotification = functions.firestore
    .document('ChatRooms/{chatRoom}/Chats/{message}')
    .onCreate((snapshot, context) => {

        console.log(snapshot.data());

    });

exports.onContactRequestNotification = functions.firestore

    .document('ContactRequests/{reqID}/{status}/{reqID2}')
    .onCreate((snapshot, context) => {

        return admin.messaging().send({
            notification: {
                title: snapshot.data().fromUserId,
                body: "This is a test notification!",
                clickAction: "FLUTTER_NOTIFICATION_CLICK",
            },
        });

    });
