# AGENTS.md

Shared instructions for AI coding agents working in this repository.

## Project

A deliberately tiny .NET 10 solution used to practise the AI platform's isolated worker. The worker clones the repository, applies a patch, then restores, builds and tests it on Linux.

```text
ScratchRepo.slnx
Directory.Build.props   shared settings: target framework, nullable, implicit usings, lock files
src/Tasks/              TaskList, TaskItem (namespace Scratch.Tasks)
src/TaskApi/            ASP.NET Core minimal API over the Tasks library
tests/Tasks.Tests/      xUnit tests of the library
tests/TaskApi.Tests/    xUnit tests of the API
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

## ASP.NET Core API (`src/TaskApi`)

- `tests/TaskApi.Tests` already exists, with `Microsoft.AspNetCore.Mvc.Testing` referenced. Do not create or change project files or lock files.
- Keep `app.Run();` and `public partial class Program;` in `Program.cs`. Without them the test server does not start.
- Endpoint code comes before `app.Run();`. Type declarations come after it.
- Take JSON request bodies as a parameter of a `record` type. Do not read `HttpContext.Request.Body` yourself.

## Usings in test files

Implicit usings do not cover the test framework or the JSON helpers. Write the ones the file needs at its top:

```csharp
using System.Net;                        // HttpStatusCode
using System.Net.Http.Json;              // PostAsJsonAsync, ReadFromJsonAsync, JsonContent
using Microsoft.AspNetCore.Mvc.Testing;  // WebApplicationFactory
using Xunit;                             // Fact, Theory, Assert, IClassFixture
```

- For a request without a body use `PostAsync(url, null)`, not `PostAsJsonAsync`.
- Each API test creates its own `WebApplicationFactory<Program>`, so that no test sees another test's tasks. Do not use `IClassFixture` and do not override `CreateHost`.

## Rules

- Keep the solution small. Do not add layers, frameworks or tooling that the task does not ask for.
- Files use LF line endings (`.gitattributes`). The worker applies patches on Linux, so CRLF would break them.
- No secrets in the repository. Do not read, print or copy the contents of `.env`.