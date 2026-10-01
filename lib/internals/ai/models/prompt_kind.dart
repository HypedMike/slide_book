/// The AI prompts whose text the user can customize in Settings.
enum PromptKind {
  outlineSystem(
    label: 'Lesson plan — instructions',
    description:
        'System prompt for the step that plans the lesson from the material.',
    placeholders: ['language'],
  ),
  outlineUser(
    label: 'Lesson plan — request',
    description: 'Message sent with the attached material to plan the lesson.',
    placeholders: ['resourceName'],
  ),
  sectionSystem(
    label: 'Section — instructions',
    description: 'System prompt for the step that writes one lesson section.',
    placeholders: ['language', 'libraries'],
  ),
  sectionUser(
    label: 'Section — request',
    description: 'Message asking for one specific section of the plan.',
    placeholders: ['resourceName', 'plan', 'sectionNumber', 'sectionTitle'],
  );

  const PromptKind({
    required this.label,
    required this.description,
    required this.placeholders,
  });

  final String label;
  final String description;

  /// Names usable as `{{name}}` in this prompt; each is replaced with its
  /// value when the prompt is sent.
  final List<String> placeholders;
}
