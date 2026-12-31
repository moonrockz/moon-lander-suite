# Moon-Lander Suite

Start with [the shared outcome](kb/intent.md), then read the [portable contracts](kb/contracts.md)
including [how to host an application](kb/hosting.md), or inspect the [shared examples](conformance/kit). This parent repository connects
[MoonBit](https://github.com/moonrockz/moon-lander),
[Scala](https://github.com/moonrockz/moon-lander-scala) and
[Blood](https://github.com/moonrockz/moon-lander-blood). Each releases independently.

## Find a change

| I need to change | Start here |
| --- | --- |
| What a user can rely on | [Knowledge bundle](kb/index.md) and [suite charter](kb/suite.md) |
| A term used in multiple languages | [Data dictionary](.mission-control/dictionary/local.ttl), readable with `mise exec -- mission-control dictionary show` |
| An observable outcome | [Gherkin kit](conformance/kit) and [required IDs](conformance/kit/required.txt) |
| A runner, library, target policy or release | [MoonBit binding](https://github.com/moonrockz/moon-lander/tree/main/tests/scala-reference) or [Scala comparison](https://github.com/moonrockz/moon-lander-scala/tree/main/scripts/tck) |

## Verify a change

Run `mise trust && mise install` after reviewing the local configuration. Use Python
3.10+ and Git. The suite pins Mission Control Insiders 3 and separate factory tools.
Run `mise run check` for the knowledge bundle, dictionary, workflow, factory and
case inventory. Each binding runs its own tests. The paired comparison covers MoonBit and Scala.

See the [factory and handoff procedure](SOFTWARE_FACTORY.md) for changing a
case and checking sibling clones. The initial kit comes from
[Moon-Lander at c5f8b76](https://github.com/moonrockz/moon-lander/tree/c5f8b766196c50944674ac9553f0fa6671572e8c/tests/scala-reference)
under the [Apache 2.0 license](LICENSE).
