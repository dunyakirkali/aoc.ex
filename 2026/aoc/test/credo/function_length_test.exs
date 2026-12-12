Code.require_file("../../credo/function_length.exs", __DIR__)

defmodule Aoc.Credo.FunctionLengthTest do
  use ExUnit.Case, async: true

  alias Aoc.Credo.FunctionLength

  setup_all do
    {:ok, _apps} = Application.ensure_all_started(:credo)
    :ok
  end

  test "counts each block clause from its definition to its closing end" do
    source = """
    defmodule Example do
      @doc "Two clauses"
      def size(:small) do
        # This clause is exactly four lines.
        :ok
      end
      def size(:large) do
        # Like this comment, the blank line below counts.

        :ok
      end
      defp short, do: :ok
    end
    """

    file = Credo.SourceFile.parse(source, "example.ex")

    assert [%Credo.Issue{line_no: 7, message: "Function clause spans 5 lines (max 4)."}] =
             FunctionLength.run(file, max_lines: 4)
  end
end
