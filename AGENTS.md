# AGENTS.md

Shared instructions for AI coding agents working in this repository.

## Project

A deliberately tiny .NET 10 solution used to practise the AI platform's isolated worker. The worker clones the repository, applies a patch, then restores, builds and tests it on Linux.

```text
ScratchRepo.slnx
Directory.Build.props   shared settings: target framework, nullable, implicit usings, lock files
src/Tasks/              TaskList, TaskItem (namespace Scratch.Tasks)
tests/Tasks.Tests/      xUnit tests
```

## Commands

Run all three, in this order, before calling a change done. They are the same commands the worker runs.

```bash
dotnet restore ScratchRepo.slnx --locked-mode
dotnet build ScratchRepo.slnx --configuration Release --no-restore
dotnet test ScratchRepo.slnx --configuration Release --no-build
```

## Dependencies

- Every project has a committed `packages.lock.json`.
- After adding or changing a package, run `dotnet restore ScratchRepo.slnx` (without `--locked-mode`) and commit the updated lock files.
- Do not add a package unless the task needs it.

## Code style

- File-scoped namespaces.
- Types are `sealed` unless inheritance is needed. Immutable data uses `record`.
- Nullable reference types are enabled; do not silence warnings with `!` without a reason.
- Put settings shared by all projects in `Directory.Build.props`, not in each `.csproj`.
- Code, comments and documentation are in English.

## Tests

- xUnit. Test names are sentences with underscores, for example `A_blank_title_is_rejected`.
- A change in behaviour comes with a test for it.

## Rules

- Keep the solution small. Do not add layers, frameworks or tooling that the task does not ask for.
- Files use LF line endings (`.gitattributes`). The worker applies patches on Linux, so CRLF would break them.
- No secrets in the repository. Do not read, print or copy the contents of `.env`.