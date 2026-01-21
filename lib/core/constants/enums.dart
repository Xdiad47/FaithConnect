enum UserRole {
  worshiper,
  leader,
}

enum Faith {
  christianity,
  islam,
  judaism,
  hinduism,
  buddhism,
  other,
}

extension UserRoleExtension on UserRole {
  String get displayName {
    switch (this) {
      case UserRole.worshiper:
        return 'Worshiper';
      case UserRole.leader:
        return 'Religious Leader';
    }
  }
}

extension FaithExtension on Faith {
  String get displayName {
    switch (this) {
      case Faith.christianity:
        return 'Christianity';
      case Faith.islam:
        return 'Islam';
      case Faith.judaism:
        return 'Judaism';
      case Faith.hinduism:
        return 'Hinduism';
      case Faith.buddhism:
        return 'Buddhism';
      case Faith.other:
        return 'Other';
    }
  }
}
