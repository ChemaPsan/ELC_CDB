class CalendarEventRecord {
  final String id;
  final String title;
  final String description;
  final DateTime eventDate;
  final DateTime? eventTime;
  final bool notificationEnabled;
  final DateTime createdAt;
  final DateTime updatedAt;

  const CalendarEventRecord({
    required this.id,
    required this.title,
    required this.description,
    required this.eventDate,
    this.eventTime,
    required this.notificationEnabled,
    required this.createdAt,
    required this.updatedAt,
  });

  DateTime get notificationDateTime =>
      DateTime(eventDate.year, eventDate.month, eventDate.day, 9);

  CalendarEventRecord copyWith({
    String? title,
    String? description,
    DateTime? eventDate,
    DateTime? eventTime,
    bool clearEventTime = false,
    bool? notificationEnabled,
    DateTime? updatedAt,
  }) {
    return CalendarEventRecord(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      eventDate: eventDate ?? this.eventDate,
      eventTime: clearEventTime ? null : eventTime ?? this.eventTime,
      notificationEnabled: notificationEnabled ?? this.notificationEnabled,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'eventDate': eventDate.toIso8601String(),
    'eventTime': eventTime?.toIso8601String(),
    'notificationEnabled': notificationEnabled,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
  };

  factory CalendarEventRecord.fromJson(Map<String, dynamic> json) {
    final now = DateTime.now();
    return CalendarEventRecord(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      eventDate: DateTime.tryParse(json['eventDate'] as String? ?? '') ?? now,
      eventTime: DateTime.tryParse(json['eventTime'] as String? ?? ''),
      notificationEnabled: json['notificationEnabled'] as bool? ?? true,
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ?? now,
      updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? '') ?? now,
    );
  }
}

class CalendarNoteRecord {
  final String id;
  final String title;
  final String content;
  final DateTime noteDate;
  final DateTime createdAt;
  final DateTime updatedAt;

  const CalendarNoteRecord({
    required this.id,
    required this.title,
    required this.content,
    required this.noteDate,
    required this.createdAt,
    required this.updatedAt,
  });

  CalendarNoteRecord copyWith({
    String? title,
    String? content,
    DateTime? noteDate,
    DateTime? updatedAt,
  }) {
    return CalendarNoteRecord(
      id: id,
      title: title ?? this.title,
      content: content ?? this.content,
      noteDate: noteDate ?? this.noteDate,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'content': content,
    'noteDate': noteDate.toIso8601String(),
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
  };

  factory CalendarNoteRecord.fromJson(Map<String, dynamic> json) {
    final now = DateTime.now();
    final content = json['content'] as String? ?? '';
    return CalendarNoteRecord(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? _fallbackTitle(content),
      content: content,
      noteDate: DateTime.tryParse(json['noteDate'] as String? ?? '') ?? now,
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ?? now,
      updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? '') ?? now,
    );
  }

  static String _fallbackTitle(String content) {
    final firstLine = content.trim().split('\n').first.trim();
    if (firstLine.isEmpty) return 'Nota';
    if (firstLine.length <= 34) return firstLine;
    return '${firstLine.substring(0, 34)}...';
  }
}

class CalendarChecklistItemRecord {
  final String id;
  final String text;
  final bool isCompleted;

  const CalendarChecklistItemRecord({
    required this.id,
    required this.text,
    required this.isCompleted,
  });

  CalendarChecklistItemRecord copyWith({String? text, bool? isCompleted}) {
    return CalendarChecklistItemRecord(
      id: id,
      text: text ?? this.text,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'text': text,
    'isCompleted': isCompleted,
  };

  factory CalendarChecklistItemRecord.fromJson(Map<String, dynamic> json) {
    return CalendarChecklistItemRecord(
      id: json['id'] as String? ?? '',
      text: json['text'] as String? ?? '',
      isCompleted: json['isCompleted'] as bool? ?? false,
    );
  }
}

class CalendarChecklistRecord {
  final String id;
  final String title;
  final DateTime checklistDate;
  final List<CalendarChecklistItemRecord> items;
  final DateTime createdAt;
  final DateTime updatedAt;

  const CalendarChecklistRecord({
    required this.id,
    required this.title,
    required this.checklistDate,
    required this.items,
    required this.createdAt,
    required this.updatedAt,
  });

  CalendarChecklistRecord copyWith({
    String? title,
    DateTime? checklistDate,
    List<CalendarChecklistItemRecord>? items,
    DateTime? updatedAt,
  }) {
    return CalendarChecklistRecord(
      id: id,
      title: title ?? this.title,
      checklistDate: checklistDate ?? this.checklistDate,
      items: items ?? this.items,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'checklistDate': checklistDate.toIso8601String(),
    'items': items.map((item) => item.toJson()).toList(),
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
  };

  factory CalendarChecklistRecord.fromJson(Map<String, dynamic> json) {
    final now = DateTime.now();
    final itemsJson = json['items'] as List<dynamic>? ?? const [];
    return CalendarChecklistRecord(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      checklistDate:
          DateTime.tryParse(json['checklistDate'] as String? ?? '') ?? now,
      items: itemsJson
          .map(
            (item) => CalendarChecklistItemRecord.fromJson(
              Map<String, dynamic>.from(item as Map),
            ),
          )
          .toList(),
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ?? now,
      updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? '') ?? now,
    );
  }
}
