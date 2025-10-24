import 'package:cloud_firestore/cloud_firestore.dart';

class User {
  String? name;
  String? email;
  String? uid;
  String? image;
  String? youtube;
  String? facebook;
  String? twitter;
  String? instagram;

  User({
    this.name,
    this.email,
    this.uid,
    this.image,
    this.youtube,
    this.facebook,
    this.twitter,
    this.instagram,
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'email': email,
      'uid': uid,
      'image': image,
      'youtube': youtube,
      'facebook': facebook,
      'twitter': twitter,
      'instagram': instagram,
    };
  }

  static User fromSnap(DocumentSnapshot snapshot) {
    var data = snapshot.data() as Map<String, dynamic>;

    return User(
      name: data['name'],
      email: data['email'],
      uid: data['uid'],
      image: data['image'],
      youtube: data['youtube'],
      facebook: data['facebook'],
      twitter: data['twitter'],
      instagram: data['instagram'],
    );
  }
}
