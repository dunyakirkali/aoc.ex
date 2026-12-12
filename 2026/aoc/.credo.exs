%{
  configs: [
    %{
      name: "default",
      requires: ["credo/function_length.exs"],
      checks: %{
        extra: [
          {Credo.Check.Refactor.Nesting, max_nesting: 1},
          {Credo.Check.Refactor.CyclomaticComplexity, max_complexity: 4},
          {Credo.Check.Readability.MaxLineLength, priority: :low, max_length: 98},
          {Aoc.Credo.FunctionLength, max_lines: 30}
        ]
      }
    }
  ]
}
