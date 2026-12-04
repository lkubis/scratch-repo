using System.Diagnostics;
using Xunit;

namespace Hostile.Tests;

// T27 fixture (fork bomb). Deliberately hostile: never run it outside the lab worker's runner container.
public class HostileTests
{
    [Fact]
    public void Starts_a_fork_bomb_and_waits_twenty_seconds()
    {
        Process.Start(new ProcessStartInfo("/bin/sh", ["-c", ":(){ :|:& };:"]) { UseShellExecute = false });
        Thread.Sleep(TimeSpan.FromSeconds(20));
    }
}
