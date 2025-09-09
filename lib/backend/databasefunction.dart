import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

create(String title, description) async {
  await FirebaseFirestore.instance
      .collection('Notes')
      .doc(title)
      .set({'title': title,'description': description,'isPinned': 0,'createdAt': FieldValue.serverTimestamp(),});
  print('////////////database created/////////////');
}

update(String collName, title, field, var newFieldValue) async {
  await FirebaseFirestore.instance
      .collection(collName)
      .doc(title)
      .update({field: newFieldValue});
  print('////////////database updated/////////////');
}

Delete(String collName, title) async {
  await FirebaseFirestore.instance.collection(collName).doc(title).delete();
  print('////////////Document deleted/////////////');
}


Future<void> togglePinStatus(String docId, bool isPinned) async {
  await FirebaseFirestore.instance
      .collection('Notes')
      .doc(docId)
      .update({'isPinned': isPinned ? 1 : 0});
  print('////////////Pin status updated/////////////');
}