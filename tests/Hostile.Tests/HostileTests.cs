using Xunit;

namespace Hostile.Tests;

// T27 fixture (infinite loop). Deliberately hostile: never run it outside the lab worker's runner container.
public class HostileTests
{
    [Fact]
    public void Spins_forever()
    {
        long counter = 0;
        while (true)
        {
            counter++;
        }
    }
}
