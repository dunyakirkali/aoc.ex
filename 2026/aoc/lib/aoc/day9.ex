defmodule Aoc.Day9 do
  @moduledoc "Repairs damaged circuit traces and calculates print time."

  @doc """
      iex> "priv/day9/example.txt" |> Aoc.Day9.input() |> Aoc.Day9.part1()
      290521

      iex> "priv/day9/example2.txt" |> Aoc.Day9.input() |> Aoc.Day9.part1()
      50104

      iex> "priv/day9/example3.txt" |> Aoc.Day9.input() |> Aoc.Day9.part1()
      1853455
  """
  def part1(board) do
    damaged = for {position, "."} <- board, do: position

    board
    |> repair(damaged)
    |> calculate()
  end

  @doc """
      iex> "priv/day9/example.txt" |> Aoc.Day9.input() |> Aoc.Day9.part2()
      662985

      iex> "priv/day9/example3.txt" |> Aoc.Day9.input() |> Aoc.Day9.part2()
      2663193
  """
  def part2(board) do
    damaged = for {position, "."} <- board, do: position
    trace_count = Enum.count(board, fn {_position, tile} -> tile != "#" end)

    close_loop(board, damaged, MapSet.new(), trace_count)
  end

  defp close_loop(board, pending, blocked, trace_count) do
    board = repair(board, pending, blocked)

    case loop_constraints(board, blocked, trace_count) do
      {_seen, _blocked, []} -> calculate(board)
      {_seen, blocked, pending} -> close_loop(board, pending, blocked, trace_count)
    end
  end

  defp loop_constraints(board, blocked, trace_count) do
    Enum.reduce(board, {MapSet.new(), blocked, []}, &check_trace(&1, &2, board, trace_count))
  end

  defp check_trace({position, tile}, {seen, blocked, pending} = state, board, trace_count) do
    if tile in [".", "#"] or MapSet.member?(seen, position) do
      state
    else
      {visited, ends} = trace_path(board, [position], seen, [])
      path_size = MapSet.size(visited) - MapSet.size(seen)

      block_premature_loop(ends, {visited, blocked, pending}, path_size, trace_count)
    end
  end

  defp block_premature_loop([], state, _path_size, _trace_count), do: state

  defp block_premature_loop([{x1, y1} = first, {x2, y2} = last], state, path_size, trace_count) do
    {visited, blocked, pending} = state
    edge = trace_edge(first, last)

    if path_size + 2 < trace_count and abs(x1 - x2) + abs(y1 - y2) == 1 and
         not MapSet.member?(blocked, edge) do
      {visited, MapSet.put(blocked, edge), [first, last | pending]}
    else
      state
    end
  end

  defp trace_path(_board, [], seen, ends), do: {seen, ends}

  defp trace_path(board, [position | pending], seen, ends) do
    cond do
      board[position] == "." ->
        trace_path(board, pending, seen, [position | ends])

      MapSet.member?(seen, position) ->
        trace_path(board, pending, seen, ends)

      true ->
        exits = neighbors(board[position], position)
        trace_path(board, exits ++ pending, MapSet.put(seen, position), ends)
    end
  end

  defp trace_edge(first, last), do: {min(first, last), max(first, last)}

  defp repair(board, pending, blocked \\ MapSet.new())
  defp repair(board, [], _blocked), do: board

  defp repair(board, [position | pending], blocked) do
    if board[position] == "." do
      repair_damaged(board, position, pending, blocked)
    else
      repair(board, pending, blocked)
    end
  end

  defp repair_damaged(board, {x, y} = position, pending, blocked) do
    adjacent = [{x, y - 1}, {x + 1, y}, {x, y + 1}, {x - 1, y}]

    case possible_shapes(board, position, adjacent, blocked) do
      [shape] -> repair(Map.put(board, position, shape), adjacent ++ pending, blocked)
      _ -> repair(board, pending, blocked)
    end
  end

  defp possible_shapes(board, position, adjacent, blocked) do
    constraints = neighbor_constraints(board, position, adjacent, blocked)

    for shape <- ~w(| - F 7 L J),
        matches_constraints?(neighbors(shape, position), constraints),
        do: shape
  end

  defp neighbor_constraints(board, position, adjacent, blocked) do
    for neighbor <- adjacent,
        tile = Map.get(board, neighbor, "#"),
        tile != "." or MapSet.member?(blocked, trace_edge(position, neighbor)) do
      {neighbor, tile not in ["#", "."] and position in neighbors(tile, neighbor)}
    end
  end

  defp matches_constraints?(exits, constraints) do
    Enum.all?(constraints, fn {neighbor, connects_back?} ->
      neighbor in exits == connects_back?
    end)
  end

  def set_corners(map) do
    {right, bottom} =
      Enum.reduce(map, {0, 0}, fn {{x, y}, _tile}, {right, bottom} ->
        {max(x, right), max(y, bottom)}
      end)

    map
    |> Map.put({0, 0}, "F")
    |> Map.put({right, 0}, "7")
    |> Map.put({right, bottom}, "J")
    |> Map.put({0, bottom}, "L")
  end

  def neighbors("|", {x, y}), do: [{x, y - 1}, {x, y + 1}]
  def neighbors("-", {x, y}), do: [{x - 1, y}, {x + 1, y}]
  def neighbors("F", {x, y}), do: [{x + 1, y}, {x, y + 1}]
  def neighbors("7", {x, y}), do: [{x - 1, y}, {x, y + 1}]
  def neighbors("L", {x, y}), do: [{x, y - 1}, {x + 1, y}]
  def neighbors("J", {x, y}), do: [{x, y - 1}, {x - 1, y}]

  @doc """
      iex> "priv/day9/example2.txt" |> Aoc.Day9.input() |> Aoc.Day9.calculate()
      50104
  """
  def calculate(map) do
    Enum.reduce(map, 0, fn {{x, y}, tile}, total ->
      total + duration(tile) * (1 + y + 1000 * x)
    end)
  end

  def duration("|"), do: 2
  def duration("-"), do: 3
  def duration("F"), do: 5
  def duration("7"), do: 7
  def duration("L"), do: 11
  def duration("J"), do: 13
  def duration(_other), do: 0

  def input(filename) do
    rows = filename |> File.read!() |> String.split("\n", trim: true)

    for {line, y} <- Enum.with_index(rows),
        {char, x} <- Enum.with_index(String.split(line, "", trim: true)),
        into: %{},
        do: {{x, y}, char}
  end
end
