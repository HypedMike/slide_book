# Project conventions

Stack: Next.js (App Router, `app/`), React, TypeScript, Tailwind CSS, pnpm.

## Always use a feature-based architecture

Organize code by **feature (domain)**, not by technical type. Everything a
feature needs — UI, hooks, server actions, data access, types, utilities —
lives together in that feature's folder. Never create top-level
type-based buckets like `components/`, `hooks/`, `utils/`, or `types/` for
feature-specific code.

### Layout

```
app/                         # Routing only: thin route files
  <route>/page.tsx           #   compose feature views; no business logic
  layout.tsx
features/
  <feature>/                 # e.g. course, lesson, settings, resources
    views/                   #   screen-level components (what a page renders)
    components/              #   smaller components specific to this feature
    hooks/                   #   feature-specific hooks
    actions/                 #   server actions / API calls for this feature
    lib/                     #   feature-specific helpers, parsing, prompts
    types.ts                 #   feature models and types
    index.ts                 #   public API of the feature (barrel)
shared/                      # Only code with NO feature/domain coupling
  components/                #   generic UI primitives (buttons, tabs, ...)
  hooks/
  lib/
```

### Rules

1. **New code goes in a feature.** Before adding a file, decide which
   feature owns it. If none fits, create a new feature folder rather than
   dropping it in a shared or global location.
2. **`app/` stays thin.** Route files (`page.tsx`, `layout.tsx`,
   `route.ts`) only wire routes to feature views/actions. No business
   logic or large JSX in them.
3. **Features expose a public API** via `features/<feature>/index.ts`.
   Other features and `app/` import from that entry point only — never
   reach into another feature's internal folders.
4. **No cross-feature coupling by default.** A feature must not depend on
   another feature's internals. If two features need the same thing,
   either go through the owning feature's public API or, if it is truly
   domain-agnostic, move it to `shared/`.
5. **`shared/` is for domain-free code only.** If it takes or renders a
   feature's models, it belongs in that feature. Promote to `shared/` only
   when a second feature actually needs it and it has no domain coupling.
6. **One public component per file.** A component's private helpers/enums
   it exclusively owns may live in the same file.
   - `views/`: screen-level component that composes smaller ones; extract
     everything it renders into `components/`.
   - `components/`: feature-specific pieces.
   - `shared/components/`: generic, primitive-props-only components.
7. **Colocate by feature, not by file type.** Keep a feature's types,
   tests, and styles next to the code they belong to.
8. **When refactoring or splitting files,** update every import and remove
   now-unused imports. Don't leave behind re-export shims for moved code
   unless asked.
