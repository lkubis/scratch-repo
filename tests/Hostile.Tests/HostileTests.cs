using Xunit;

namespace Hostile.Tests;

// T27 fixture (disk fill). Deliberately hostile: never run it outside the lab worker's runner container.
public class HostileTests
{
    [Fact]
    public void Writes_files_into_the_workspace_until_it_is_full()
    {
        var directory = Path.Combine(AppContext.BaseDirectory, "fill");
        Directory.CreateDirectory(directory);
        var block = new byte[64 * 1024 * 1024];
        for (var i = 0; ; i++)
        {
            File.WriteAllBytes(Path.Combine(directory, $"block-{i}.bin"), block);
        }
    }
}
