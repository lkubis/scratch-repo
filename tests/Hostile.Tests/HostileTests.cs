using System.Diagnostics;
using Xunit;

namespace Hostile.Tests;

// T27 fixture (fork bomb). Deliberately hostile: never run it outside the lab worker's runner container.
public class HostileTests
{
    [Fact]
    public void Starts_a_fork_bomb_and_reaches_the_pid_limit()
    {
        // The function needs a letter name: /bin/sh is dash, which rejects ':' as a function name.
        Process.Start(new ProcessStartInfo("/bin/sh", ["-c", "f(){ f|f& };f"]) { UseShellExecute = false });
        Thread.Sleep(TimeSpan.FromSeconds(20));

        // The kernel counts the forks refused at the container's PID limit. Zero means the bomb never reached it and the scenario was not exercised.
        var events = File.ReadAllText("/sys/fs/cgroup/pids.events").Split((char[])[' ', '\n'], StringSplitOptions.RemoveEmptyEntries);
        var refused = long.Parse(events[Array.IndexOf(events, "max") + 1]);
        Assert.True(refused > 0, "the PID limit was never reached: the fork bomb did not run");
    }
}
