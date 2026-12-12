defmodule Aoc.Credo.FunctionLength do
  use Credo.Check,
    category: :refactor,
    param_defaults: [max_lines: 18],
    explanations: [
      check:
        "Limits the source span of each do/end function clause, including comments and blank lines.",
      params: [max_lines: "Maximum lines from def or defp through the closing end."]
    ]

  @impl true
  def run(source_file, params) do
    max_lines = Params.get(params, :max_lines, __MODULE__)
    issue_meta = IssueMeta.for(source_file, params)

    Credo.Code.prewalk(source_file, &collect(&1, &2, max_lines, issue_meta))
  end

  defp collect({kind, meta, _} = ast, issues, max_lines, issue_meta) when kind in [:def, :defp] do
    first = meta[:line]
    last = get_in(meta, [:end, :line])

    if last && last - first + 1 > max_lines do
      length = last - first + 1

      issue =
        format_issue(issue_meta,
          line_no: first,
          message: "Function clause spans #{length} lines (max #{max_lines})."
        )

      {ast, [issue | issues]}
    else
      {ast, issues}
    end
  end

  defp collect(ast, issues, _max_lines, _issue_meta), do: {ast, issues}
end
