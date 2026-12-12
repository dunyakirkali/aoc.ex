%{
  configs: [
    %{
      name: "default",
      checks: %{
        extra: [
          {Credo.Check.Refactor.Nesting, max_nesting: 1},
          {Credo.Check.Refactor.CyclomaticComplexity, max_complexity: 4},
          {Credo.Check.Readability.MaxLineLength, priority: :low, max_length: 98}
        ]
      }
    }
  ]
}
