# Component file organization

Every widget/component gets its own file — don't define more than one
public component (or a component plus the enums/helpers it owns) per file.
A private `State` class for a `StatefulWidget`/`ConsumerStatefulWidget` stays
in the same file as its widget, same as normal Flutter convention.

Where a component's file goes depends on its size and how domain-specific
it is:

- **`<domain>/views/`** — a screen-level component: something routed to
  directly (e.g. `LessonView`, `SettingsView`) or otherwise a "big" parent
  component that composes several smaller ones. Only the view class (plus
  its private `State`) lives here — extract everything it renders into
  components.
- **`<domain>/components/`** — a smaller component that's part of a view,
  but is specific to that domain: it takes or renders that domain's models
  (e.g. `Resource`, `Lesson`, `Course`), or otherwise wouldn't make sense
  reused in an unrelated domain. Example: `course/components/resource_card.dart`.
- **`shared/components/`** — a smaller component with no domain coupling:
  it only takes primitives/callbacks and could be dropped into any domain
  unchanged. These follow the existing `DS`-prefixed naming convention
  (`DSButton`, `DSTabBar`, `DSSectionLabel`, ...).

An enum that only exists to parameterize one component (e.g. a tab
selector) lives in that component's file and is exported from there,
rather than getting a file of its own.

When splitting an existing file, update every call site and re-check for
now-unused imports in the file you split from.
