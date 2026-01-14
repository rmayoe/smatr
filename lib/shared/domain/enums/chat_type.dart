enum ChatType {
  user,
  ai;

  String get title {
    switch (this) {
      case ChatType.user:
        return 'User';
      case ChatType.ai:
        return 'AI';
    }
  }
}
