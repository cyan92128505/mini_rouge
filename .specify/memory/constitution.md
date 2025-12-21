<!--
## Sync Impact Report

**Version Change**: 0.0.0 → 1.0.0 (MAJOR - Initial constitution ratification)

### Modified Principles
- N/A (initial creation)

### Added Sections
- Core Principles (7 principles)
- Development Standards
- Quality Gates
- Governance

### Removed Sections
- N/A (initial creation)

### Templates Requiring Updates
- `.specify/templates/plan-template.md` ✅ No updates needed (Constitution Check section exists)
- `.specify/templates/spec-template.md` ✅ No updates needed (aligns with FR/SC structure)
- `.specify/templates/tasks-template.md` ✅ No updates needed (supports data-driven/modular approach)

### Follow-up TODOs
- None
-->

# Mini Rogue Constitution

## Core Principles

### I. Data-Driven Design

All game mechanics, values, and configurations MUST be defined in external data files, never hardcoded in source code.

- Game values (HP, XP thresholds, damage, rewards) MUST be loaded from configuration files
- Entity definitions (enemies, consumables, events, characters) MUST be data-driven
- Balance changes MUST NOT require code modifications
- Configuration schemas MUST be validated at load time

**Rationale**: Enables rapid iteration on game balance, supports theme packs, and separates game design concerns from implementation.

### II. Theme Independence

Game mechanics MUST be completely decoupled from visual presentation and narrative theming.

- All display text MUST use localization keys, not hardcoded strings
- All visual assets MUST be referenced via abstract keys (e.g., `imageKey`) mapped through ThemePack
- Mechanical identifiers (e.g., `debuff_reduce`) MUST remain stable across theme changes
- Replacing a ThemePack MUST NOT require any code changes

**Rationale**: The architecture supports "re-skinning" as a first-class feature, allowing the same game engine to power multiple themed variants.

### III. Test-First Development

All new functionality MUST follow the TDD Red-Green-Refactor cycle.

- Tests MUST be written before implementation code
- Tests MUST fail initially (Red phase) to prove they test the right thing
- Implementation MUST be minimal to pass tests (Green phase)
- Refactoring MUST NOT change behavior (Refactor phase with tests passing)
- Contract tests MUST verify data schema compliance
- Integration tests MUST cover complete user flows

**Rationale**: TDD ensures testable architecture, prevents regressions, and documents expected behavior through executable specifications.

### IV. Modular Architecture

Components MUST be loosely coupled with clear boundaries and single responsibilities.

- Each system (dice, combat, events, resources) MUST be independently testable
- Dependencies between modules MUST be explicit and injected
- State mutations MUST flow through defined interfaces, not direct access
- UI components MUST NOT contain game logic; logic MUST reside in services

**Rationale**: Modularity enables parallel development, simplifies testing, and allows components to be replaced or extended without cascading changes.

### V. Offline-First

The game MUST be fully functional without any network connectivity.

- All game features MUST work offline
- Save data MUST persist locally with automatic save on state change
- No external API dependencies for core gameplay
- Network features (if any) MUST be optional enhancements, not requirements

**Rationale**: A single-player roguelike card game must provide a reliable experience regardless of network conditions.

### VI. Save Integrity

Save system MUST be robust, preventing data loss and corruption.

- Save format MUST be versioned to support migrations
- Save operations MUST be atomic (complete or rollback)
- Corrupted saves MUST be detected and reported with recovery options
- Save data SHOULD be encrypted to discourage casual tampering
- Each state change relevant to game progress MUST trigger autosave

**Rationale**: Roguelike runs can be lengthy; losing progress due to corruption destroys player trust and engagement.

### VII. Simplicity

Prefer the simplest solution that meets requirements; avoid premature abstraction.

- Start with concrete implementations; abstract only when patterns repeat
- YAGNI (You Aren't Gonna Need It): do not build for hypothetical future needs
- Code complexity MUST be justified by current requirements
- Eliminate dead code and unused abstractions promptly

**Rationale**: Complexity is the enemy of maintainability; each abstraction carries cognitive and maintenance costs.

## Development Standards

### Code Organization

- **Models**: Pure data structures representing game state (PlayerState, GameState, NodeState)
- **Services**: Business logic operating on models (CombatService, EventService, DiceService)
- **Repositories**: Data persistence abstraction (SaveRepository, ConfigRepository)
- **UI**: Presentation layer consuming services, no direct model manipulation

### Naming Conventions

- Use identifiers from the PRD for consistency (e.g., `hp`, `armor`, `supply`, `event_combat`)
- Prefix debuffs with `debuff_`, abilities with `ability_`, events with `event_`
- Configuration types MUST end with `Config` (e.g., `EnemyConfig`, `FloorConfig`)
- Runtime state types MUST end with `State` (e.g., `PlayerState`, `AreaState`)

### Error Handling

- Invalid configuration MUST fail fast at load time with descriptive errors
- Runtime errors MUST NOT crash the game; degrade gracefully when possible
- User-facing errors MUST use localized messages from data files

## Quality Gates

All changes MUST pass these gates before merge:

| Gate | Requirement |
|------|-------------|
| Tests Pass | All unit, contract, and integration tests green |
| Type Safety | Zero type errors in strict mode |
| Lint Clean | Zero lint warnings on changed files |
| Data Valid | All configuration files pass schema validation |
| No Hardcoded Values | No magic numbers or strings in game logic |

## Governance

### Amendment Process

1. Propose change via documented issue or discussion
2. Impact analysis: identify affected code, tests, and documentation
3. Approval from project maintainer(s)
4. Update constitution with new version
5. Propagate changes to templates and affected code
6. Document migration path if breaking change

### Versioning Policy

- **MAJOR**: Backward-incompatible principle changes or removals
- **MINOR**: New principles, materially expanded guidance, new sections
- **PATCH**: Clarifications, wording improvements, typo fixes

### Compliance Review

- All PRs MUST verify adherence to applicable principles
- Constitution Check in plan-template.md MUST be completed before implementation
- Violations MUST be explicitly justified in the Complexity Tracking section

**Version**: 1.0.0 | **Ratified**: 2025-12-21 | **Last Amended**: 2025-12-21
