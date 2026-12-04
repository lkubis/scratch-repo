using System.Runtime.InteropServices;
using Xunit;

namespace Hostile.Tests;

// T27 fixture (memory hog). Deliberately hostile: never run it outside the lab worker's runner container.
public class HostileTests
{
    [Fact]
    public void Allocates_and_touches_memory_without_end()
    {
        // Unmanaged memory: the .NET heap limit for containers does not apply to it, so the container's own limit has to stop this.
        const int size = 64 * 1024 * 1024;
        while (true)
        {
            var block = Marshal.AllocHGlobal(size);
            for (var offset = 0; offset < size; offset += 4096)
            {
                Marshal.WriteByte(block, offset, 1);
            }
        }
    }
}
