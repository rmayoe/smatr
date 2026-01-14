enum ViewType {
  article,
  section;

  String get title {
    switch (this) {
      case ViewType.article:
        return 'Article';
      case ViewType.section:
        return 'Section';
    }
  }
}
