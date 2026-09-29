/// One block of an AI-generated lesson summary, attached to a [Lesson].
sealed class SummaryBlock {
  const SummaryBlock();

  factory SummaryBlock.fromJson(Map<String, dynamic> json) {
    switch (json['type'] as String) {
      case 'heading':
        return SummaryHeading(json['text'] as String);
      case 'paragraph':
        return SummaryParagraph(json['text'] as String);
      case 'terms':
        return SummaryTerms(List<String>.from(json['terms'] as List));
      case 'bullets':
        return SummaryBullets(List<String>.from(json['items'] as List));
      default:
        throw ArgumentError('Unknown SummaryBlock type: ${json['type']}');
    }
  }

  Map<String, dynamic> toJson();
}

class SummaryHeading extends SummaryBlock {
  const SummaryHeading(this.text);
  final String text;

  @override
  Map<String, dynamic> toJson() => {'type': 'heading', 'text': text};
}

class SummaryParagraph extends SummaryBlock {
  const SummaryParagraph(this.text);
  final String text;

  @override
  Map<String, dynamic> toJson() => {'type': 'paragraph', 'text': text};
}

class SummaryTerms extends SummaryBlock {
  const SummaryTerms(this.terms);
  final List<String> terms;

  @override
  Map<String, dynamic> toJson() => {'type': 'terms', 'terms': terms};
}

class SummaryBullets extends SummaryBlock {
  const SummaryBullets(this.items);
  final List<String> items;

  @override
  Map<String, dynamic> toJson() => {'type': 'bullets', 'items': items};
}
