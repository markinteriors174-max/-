class PushAlertItem {
  final String id;
  final String title;
  final String body;
  final String clientName;
  final bool isRead;
  final DateTime createdAt;

  const PushAlertItem({
    required this.id,
    required this.title,
    required this.body,
    required this.clientName,
    this.isRead = false,
    required this.createdAt,
  });

  factory PushAlertItem.fromMap(String id, Map<String, dynamic> map) {
    final ts = map['createdAt'];
    return PushAlertItem(
      id: id,
      title: (map['title'] ?? 'New Client Profile').toString(),
      body: (map['body'] ?? '').toString(),
      clientName: (map['clientName'] ?? '').toString(),
      isRead: map['isRead'] == true,
      createdAt: ts is DateTime ? ts : DateTime.now(),
    );
  }
}
