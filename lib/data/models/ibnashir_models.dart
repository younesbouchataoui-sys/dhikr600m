import 'package:flutter/material.dart';

enum SectionType {
  matn,
  definition,
  evidence,
  scholars,
  summary,
  contemporary,
  references,
}

class IbnAshirBook {
  final String id;
  final String title;
  final String icon;
  final Color color;
  final String description;
  final List<IbnAshirPart> parts;

  const IbnAshirBook({
    required this.id,
    required this.title,
    required this.icon,
    required this.color,
    required this.description,
    required this.parts,
  });
}

class IbnAshirPart {
  final String id;
  final String title;
  final String description;
  final String icon;
  final List<IbnAshirChapter> chapters;

  const IbnAshirPart({
    required this.id,
    required this.title,
    required this.description,
    this.icon = '📖',
    required this.chapters,
  });
}

class IbnAshirChapter {
  final String id;
  final String title;
  final String description;
  final List<IbnAshirSection> sections;

  const IbnAshirChapter({
    required this.id,
    required this.title,
    required this.description,
    required this.sections,
  });
}

class IbnAshirSection {
  final String id;
  final String title;
  final String content;
  final SectionType type;

  const IbnAshirSection({
    required this.id,
    required this.title,
    required this.content,
    required this.type,
  });
}
