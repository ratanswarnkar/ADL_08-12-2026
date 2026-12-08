import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

enum PostVisibility {
  public('public'),
  friends('friends'),
  myself('myself');

  const PostVisibility(this.value);
  final String value;

  static PostVisibility fromString(String value) {
    return PostVisibility.values.firstWhere(
      (e) => e.value == value,
      orElse: () => PostVisibility.public,
    );
  }

  String get displayName {
    switch (this) {
      case PostVisibility.public:
        return 'Public';
      case PostVisibility.friends:
        return 'Friends';
      case PostVisibility.myself:
        return 'Only Me';
    }
  }

  IconData get icon {
    switch (this) {
      case PostVisibility.public:
        return CupertinoIcons.globe;
      case PostVisibility.friends:
        return Icons.people_alt;
      case PostVisibility.myself:
        return CupertinoIcons.lock_fill;
    }
  }
}

