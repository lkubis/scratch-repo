# Copilot instructions

Follow [AGENTS.md](../AGENTS.md), the single source of project instructions. The points below repeat the essentials for Copilot features that do not read it.

- .NET 10 solution `ScratchRepo.slnx`: code in `src/Tasks/`, xUnit tests in `tests/Tasks.Tests/`.
- Verify with `dotnet restore ScratchRepo.slnx --locked-mode`, then `dotnet build` and `dotnet test` in `Release`.
- After a package change, restore without `--locked-mode` and commit the `packages.lock.json` files.
- Keep LF line endings and keep the solution small.
- No secrets in the repository; do not read or copy `.env`.