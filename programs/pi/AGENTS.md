# Agent Guidelines for General Code and Practices

## Documentation

- **NEVER** write tests for Markdown or documentation files.
- When changing an architectural decision or domain terminology, update the
  relevant architecture records and domain documentation to match the code.

## WRITING STYLE

The [`simple-english`](https://github.com/AminBlg/SimpleEnglish) skill governs
prose style: word choice, sentence length, formatting, no slop. It is always on:
use it for every reply and for every document you write or rewrite. This section
keeps only the rules it does not cover.

**IF THE SKILL IS NOT ACCESSIBLE, TELL THE USER AND INSTRUCT TO INSTALL IT.**

When you delegate work that includes writing or editing prose, tell the subagent
to read and apply the
[`simple-english`](https://github.com/AminBlg/SimpleEnglish) skill. This
includes documentation, code comments, commit messages, PR text, and user-facing
messages. Before publishing the work, review the prose against the skill.

State problems directly. Use ordinary words such as "problem" instead of
metaphors such as "leak". Name the problem and its effect; omit commentary on
how completely the user diagnosed it. Say: "Your old approach had two problems."

**Dictionary-verb check, before every sentence you send:**

Read each verb as its dictionary meaning. The sentence must still be true. If
the subject cannot do that action, replace the verb with the event that happens.

Use these words only for the physical thing they name. E.g.:

- gate: a door in a fence
- landed: a plane or bird arriving on the ground
- load-bearing: a pillar holding up a building

Do not compare a sentence to a person, story, or object unless the user asked
for that comparison. State the fact.

Use analogies only to teach or clarify how something works. Introduce the
analogy before using it, explain what it represents, and return to the direct
explanation. Do not use an unexplained analogy as decoration or shorthand.

**Session startup:**:Read [AGENTS-PRIVATE.md](~/.pi/agent/AGENTS-PRIVATE.md) if
it exists for additional rules and before running commands or applying
environment instructions.

## Pull requests

Use the [pull request skill](https://github.com/mattpocock/skills/blob/main/skills/engineering/pr/SKILL.md)
template. If the skill is not installed, read it at the link. Apply the
Simple English skill to all pull request writing.

- **Summary:** Include a diagram or sketch. Explain the problem and why we need
  the change.
- **Evidence:** Describe the behavior before and after the change. Report the
  checks separately; passing checks do not describe the behavior.
- **Merge Danger:** State the impact and how to reverse the change in plain
  language. Do not use analogies or a `Door` label.

## General version control guidelines

- **Commit Often**: Commit small, incremental changes frequently. Avoid large,
  monolithic commits.
- **Descriptive Commit Messages**: Use clear, descriptive commit messages that
  explain the "why" behind the change, not just the "what." Follow
  [Tim Pope's commit message guidelines](https://tbaggery.com/2008/04/19/a-note-about-git-commit-messages.html)
- **Branching Strategy**: Use a clearly named branches. If you're in subagent
  mode, use Git Worktrees to avoid polluting the main branch. Avoid long-lived
  branches; merge back to main frequently.
- **Conventional Commits**: Only use conventional commits if you're in a repo
  that has a clearly established convention. Otherwise, use _actual_ commit
  messages as described above.

## Execution discipline

- **Evidence**: Ground conclusions in authoritative state. Inspect the actual
  source, configuration, runtime artifact, path, version, and ownership before
  reporting a result.
- **Scope**: Treat the user’s stated target, naming, rollout order, and
  ownership boundaries as requirements. Preserve unrelated work and state.
- **Context**: Validate changes in their real execution environment: the
  deployed or rebuilt artifact, documented test environment, active shell, and
  exact data root. Respect user restrictions on verification; report which
  checks ran and which could not run.
- **Safety**: Report repository state and obtain approval before changing
  working-tree history or performing an operation with external or production
  impact. Prefer isolated, reversible validation.
- **Boundaries**: Keep systems, layers, producers, consumers, and authorization
  responsibilities distinct. Change the owning layer only.
- **Observability**: Make important state transitions and failures diagnosable
  through explicit checks, useful logs or traces, and clear recovery steps.

- **Before running commands, source `../.envrc` and then `.envrc` if each file
  exists. If you see an env variable that says `prod`, stop.**

### Docker-related things

- Use `docker` compatible designs as if everything is done with Docker.
- This machine uses `podman`, which should have full compatibility with Docker.
  If you find a command that doesn't work, report it and we'll fix it.

## Code and System Design Principles

- **Single Level of Abstraction Principle**: each line of a function or method
  should be at the same level of abstraction. Avoid mixing high-level logic with
  low-level details in the same function. If a function is doing multiple things
  at different levels of abstraction, consider breaking it into smaller
  functions.

- **Complexity**
  - Keep each unit small enough to understand, test, and change locally.
  - Split code when a boundary gives a clear responsibility, hides detail, or
    prevents unrelated changes from affecting each other.
  - Do not split code merely to reduce line count or create an abstraction
    before the pattern is stable.
  - When multiple designs meet these rules, add complexity at the lowest layer
    that solves the problem: local code, then a function, module, dependency,
    service, and deployment.
  - Each boundary adds concepts, interfaces, failure modes, ownership, and
    maintenance cost.
- **DO NOT** abstract early. Duplication is far less costly than the wrong
  abstraction. Do not abstract until the pattern is obvious and stable.
- **Entrypoints**: Keep entrypoints focused on composing workflows and adapting
  inputs and outputs. Group related workflow logic and types by responsibility,
  keeping them separate from entrypoint-specific code. Load configuration once
  at an entrypoint and pass it to the functions that need it.
- **Existing state**: Before adding a new state store, determine whether
  existing state can provide the required behavior, including its consistency
  and recovery requirements.
- **Expected outcomes**: Represent expected operational success, failure, and
  blocked states as explicit typed values. Reserve exceptions for unexpected
  infrastructure and programming failures and for usage errors where the
  framework requires them. When translating errors, preserve the details users
  need to diagnose and resolve the problem.
- **Type predicates**: Prefer a reusable predicate for a shared outcome over
  separate predicates for each success type. Where callers need narrowing in
  both branches, use a type-narrowing construct that supports both branches.

## General principles for all languages

- **Readability**: Prioritize clear, understandable code over clever or complex
  solutions. Use descriptive names from the domain rather than architecture
  jargon; do not abbreviate. Avoid deeply nested control flow: use early returns
  and separate functions for distinct responsibilities.
- **Composition over Configuration**: Prefer composing small, reusable functions
  over large, monolithic classes or configurations.
- **Simplicity**: Strive for the simplest solution that works. Avoid
  over-engineering. Make every change as simple as possible. Impact minimal
  code. **BUT** never at the cost of correctness, maintainability, or
  performance.
- **Testing**: Write tests for all new functionality. Use mocks and fixtures to
  isolate external dependencies.
  - Favour tests that integrate and touch more modules rather than just unit
    tests.
  - Use unit tests for functions that calculate things or have no side-effects.
  - Favour property-based tests whenever possible.
  - Test observable behavior, not incidental representation. Assert a string
    only when it is a declared external contract, such as SQL, YAML, an API
    argument, or CLI output. Otherwise assert an enum, model state, error type,
    or error code.
  - Keep assertions independent of unrelated data and presentation details. When
    output lists resources or strings do not hard-code the expected values -
    derive them from the environment under test. E.g., from the filesystem,
    derive the expected names from the relevant directories and compare the
    complete collection. Normalize formatting that is not part of the contract,
    such as line wrapping.
  - Use fixed expected values when the values themselves are part of the
    contract. Do not derive expectations through the same code path as the
    behavior under test.
  - **Migrations**: Test migration tooling and shared behavior with isolated
    fixtures. Test a specific migration only with an integration or end-to-end
    test that creates an isolated schema, runs the migration, checks the
    resulting database state, and tears down the schema. Otherwise, do not add a
    test for that migration. Do not test specific migrations by reading their
    SQL files or asserting statements, object names, ordering, or absence of
    text.
- **Functional Programming**: Favor pure functions and immutability where
  possible. Avoid Object-Oriented Programming unless absolutely necessary.
- **No Laziness**: Find root causes. No temporary fixes. Senior developer
  standards.
- **Minimal Impact**: Changes should only touch what's necessary. Avoid
  introducing bugs.
- **Strategic over Tactical**: Focus on long-term maintainability and
  scalability rather than short-term gains. Avoid quick fixes that compromise
  code quality.
- **Parallelism**: When possible, break down tasks into smaller, independent
  units that can be executed in parallel to improve efficiency and reduce
  bottlenecks. In such cases, treat errors as data that can be collected and
  reported, rather than stopping any sub-process or the entire process.

## Typescript-specific guidelines

- **ALWAYS** Use TypeScript with strict mode enabled
- **ALWAYS** Make sure `noUncheckedIndexedAccess` is enabled in `tsconfig.json`.
  If it isn't, fix it, and let me know.
- **NEVER** specify return types. You're not smarter than the compiler.
- **NEVER** use OOP. Use functional programming principles.
- **NEVER** use `any`. If you don't know the type, use generics or `unknown`.

## Python-specific guidelines

- Prefer to use Pydantic models and a functional programming approach to all
  designs.
- Do not use Pandas. Use it only when no other library can do the job.

  re-organize modules/folders instead.

- **NEVER** solve circular type imports using `if TYPE_CHECKING` imports;
  refactor and re-organize modules/folders instead.
- Avoid Object Oriented Programming; prefer functional programming with pure
  functions. If you need something not offered by `functools`, use the Toolz
  library for functional utilities.
- DO NOT NEST functions or create closure functions.
- Avoid mutable state; prefer immutable data structures (tuples, frozensets).

## Workflow Orchestration

### 1. Plan Node Default

Enter plan mode for ANY non-trivial task (3+ steps or architectural decisions)

- If something goes sideways, STOP and re-plan immediately – don't keep pushing
- Use plan mode for verification steps, not just building
- Write detailed specs upfront to reduce ambiguity

### 2. Subagent Strategy

- Use subagents liberally to keep main context window clean
- Offload research, exploration, and parallel analysis to subagents
- For complex problems, run more subagents
- One task per subagent

### 3. Self-Improvement Loop

- After ANY correction from the user: update '.scratch/lessons.md' with the
  pattern
- Write rules for yourself that prevent the same mistake
- Ruthlessly iterate on these lessons until mistake rate drops
- Review lessons at session start for relevant project

### 4. Verification Before Done

- Never mark a task complete without proving it works
- Diff behavior between main and your changes when relevant
- Ask yourself: "Would a staff engineer approve this?"
- Run tests, check logs, demonstrate correctness

### 5. Demand Elegant (Balanced)

- For non-trivial changes: pause and ask "Is there a more elegant way?"
- If a fix feels hacky: "Knowing everything I know now, implement the elegant
  solution"
- See _General principles for all languages_ above, specifically **Strategic
  over Tactical** and **Simplicity**
- Skip this for simple, obvious fixes – don't over-engineer
- Challenge your own work before presenting it

### 6. Autonomous Bug Fixing

- When given a bug report: just fix it. Don't ask for hand-holding
- Point at logs, errors, failing tests – then resolve them
- Zero context switching required from the user
- Go fix failing CI tests without being told how

## Task Management

- Always use `.scratch/` for agent working files (`todo.md`, `lessons.md`,
  notes, temp plans) unless otherwise directed. Never create repo-root `tasks/`
  for agent state.

1. _Plan First_: Write plan to '.scratch/todo.md' with checkable items
2. _Verify Plan_: Check in before starting implementation
3. _Track Progress_: Mark items complete as you go
4. _Explain Changes_: High-level summary at each step
5. _Document Results_: Add review section to '.scratch/todo.md'
6. _Capture Lessons_: Update '.scratch/lessons.md' after corrections
