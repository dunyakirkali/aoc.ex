# Aoc

**TODO: Add description**

## Solution walkthroughs

- [Day 1](docs/day1.html)
- [Day 2](docs/day2.html)
- [Day 3](docs/day3.html)
- [Day 4 · Perilous Pier](docs/day4.html)
- [Day 5 · Calculator buttons](docs/day5.html)
- [Day 6 · Wired lights](docs/day6.html)
- [Day 7 · Landmark clues](docs/day7.html)
- [Day 8 · Password sequence](docs/day8.html)
- [Day 9 · Peaceful Parlor](docs/day9.html)
- [Day 10 · Robot broadcasts](docs/day10.html)

## Tests

Install [Elan](https://github.com/leanprover/elan) and make sure `lake` is on your
`PATH`. Elan uses the Lean version pinned in `lean-toolchain` to build Lynx and
check a test-side model of the Day 1 ranked product. ExUnit compares the model
with both solvers on an input with distinct frequencies.

[What Lean checks in Day 1](docs/day1-lean.html) walks through the laws and the
solver comparison.

```sh
mix deps.get
mix test
mix test --only laws
```

## Installation

If [available in Hex](https://hex.pm/docs/publish), the package can be installed
by adding `aoc` to your list of dependencies in `mix.exs`:

```elixir
def deps do
  [
    {:aoc, "~> 0.1.0"}
  ]
end
```

Documentation can be generated with [ExDoc](https://github.com/elixir-lang/ex_doc)
and published on [HexDocs](https://hexdocs.pm). Once published, the docs can
be found at <https://hexdocs.pm/aoc>.

