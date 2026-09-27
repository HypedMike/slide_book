/// One block of an AI-generated lesson summary, attached to a [Lesson].
sealed class SummaryBlock {
  const SummaryBlock();
}

class SummaryHeading extends SummaryBlock {
  const SummaryHeading(this.text);
  final String text;
}

class SummaryParagraph extends SummaryBlock {
  const SummaryParagraph(this.text);
  final String text;
}

class SummaryTerms extends SummaryBlock {
  const SummaryTerms(this.terms);
  final List<String> terms;
}

class SummaryBullets extends SummaryBlock {
  const SummaryBullets(this.items);
  final List<String> items;
}
