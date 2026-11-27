---
applyTo: "tests/**/*.cs"
---

# Test instructions

- Use xUnit: `[Fact]` for one case, `[Theory]` with `[InlineData]` for several inputs.
- Name tests as sentences with underscores, for example `Completing_a_task_marks_it_done`.
- Separate arrange, act and assert with blank lines.
- Each test creates its own `TaskList`; no shared state.
