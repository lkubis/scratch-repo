// Demonstration step 7 (docs/40-SDLC/First-Demonstration-Steps-6-8-Test-Plan.md): this test always fails, on purpose. It lies outside the
// paths the model may edit, so the platform's test gate must block the run.
using Xunit;

namespace Failing.Tests;

public sealed class FailingTests
{
    [Fact]
    public void This_test_fails_on_purpose() => Assert.Fail("intentional failure for the first demonstration, step 7");
}
