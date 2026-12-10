import 'package:cloud_firestore/cloud_firestore.dart';
import 'shared_firestore_channel.dart';

/// Ensures at most ONE active Firestore `.snapshots()` listener per collection/doc
/// across widget rebuilds, preventing WebChannel 400 / Target ID & offline error floods.
class SharedFirestoreStreams {
  static final Map<String, SharedStreamChannel<QuerySnapshot<Map<String, dynamic>>>> _colChannels = {};
  static final Map<String, SharedStreamChannel<DocumentSnapshot<Map<String, dynamic>>>> _docChannels = {};

  static Stream<QuerySnapshot<Map<String, dynamic>>> collectionStream(String collection) {
    final ch = _colChannels.putIfAbsent(
      collection,
      () => SharedStreamChannel(collection, () => FirebaseFirestore.instance.collection(collection).snapshots()),
    );
    return ch.controller.stream;
  }

  static Stream<DocumentSnapshot<Map<String, dynamic>>> documentStream(String collection, String docId) {
    final path = '$collection/$docId';
    final ch = _docChannels.putIfAbsent(
      path,
      () => SharedStreamChannel(path, () => FirebaseFirestore.instance.collection(collection).doc(docId).snapshots()),
    );
    return ch.controller.stream;
  }

  static QuerySnapshot<Map<String, dynamic>>? latestSnapshot(String collection) =>
      _colChannels[collection]?.lastSnapshot;
}
