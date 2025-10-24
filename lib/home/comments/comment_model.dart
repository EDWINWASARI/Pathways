import 'package:cloud_firestore/cloud_firestore.dart';

class Comment {
  String? userName;
  String? commentText;
  String? userProfileImage;
  String? commentID;
  String? userID;
  final publishedDateTime;
  List? commentLikesList;

  Comment({
    this.userName,
    this.commentText,
    this.userProfileImage,
    this.commentID,
    this.userID,
    this.publishedDateTime,
    this.commentLikesList,
  });

  Map<String, dynamic> toJson() => {
    'userName': userName,
    'commentText': commentText,
    'userProfileImage': userProfileImage,
    'commentID': commentID,
    'userID': userID,
    'publishedDateTime': publishedDateTime,
    'commentLikesList': commentLikesList,
  };

  static Comment fromDocumentSnapshot(DocumentSnapshot snapshotDoc) {
    var documentSnapshot = snapshotDoc.data() as Map<String, dynamic>;

    return Comment(
      userName: documentSnapshot['userName'],
      commentText: documentSnapshot['commentText'],
      userProfileImage: documentSnapshot['userProfileImage'],
      userID: documentSnapshot['userID'],
      commentID: documentSnapshot['commentID'],
      publishedDateTime: documentSnapshot['publishedDateTime'],
      commentLikesList: documentSnapshot['commentLikesList'],
    );
  }
}
