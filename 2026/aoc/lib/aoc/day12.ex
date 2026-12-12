defmodule Aoc.Day12 do
  @moduledoc "Finds shortest routes through recursively assembled rooms."

  @doc """
      iex> "priv/day12/example.txt" |> Aoc.Day12.input() |> Aoc.Day12.part1()
      19472200
  """
  def part1(rooms, expansions \\ 8) do
    {_, root, mundane} = List.keyfind!(rooms, "T", 0)
    template_size = width(root)
    child_size = width(mundane)
    layouts = Map.new(rooms, fn {name, layout, _} -> {name, layout} end)

    summaries =
      Map.new(rooms, fn {name, _, tiles} -> {name, summarize_mundane(tiles, child_size)} end)

    {summaries, child_size} =
      Enum.reduce(1..expansions//1, {summaries, child_size}, fn _, state ->
        expand_summaries(state, layouts, template_size)
      end)

    right = child_size * template_size - 1

    root
    |> compose(summaries, child_size, template_size)
    |> Enum.flat_map(fn
      {{0, _}, {^right, _}, distance} -> [distance]
      _ -> []
    end)
    |> Enum.min(fn -> nil end)
  end

  defp summarize_mundane(tiles, size) do
    floor = for {pos, "."} <- tiles, into: MapSet.new(), do: pos
    edges = for {x, y} = a <- floor, b <- [{x + 1, y}, {x, y + 1}], b in floor, do: {a, b, 1}

    summarize(edges, size)
  end

  defp expand_summaries({summaries, size}, layouts, template_size) do
    next =
      Map.new(layouts, fn {name, layout} ->
        {name, compose(layout, summaries, size, template_size)}
      end)

    {next, size * template_size}
  end

  defp width(grid), do: Enum.count(grid, fn {{_, y}, _} -> y == 0 end)

  defp compose(layout, summaries, child_size, template_size) do
    edges =
      for {{x, y}, name} <- layout,
          {{ax, ay}, {bx, by}, distance} <- Map.fetch!(summaries, name) do
        ox = x * child_size
        oy = y * child_size
        {{ox + ax, oy + ay}, {ox + bx, oy + by}, distance}
      end

    ports =
      Enum.reduce(edges, MapSet.new(), fn {a, b, _}, ports ->
        ports |> MapSet.put(a) |> MapSet.put(b)
      end)

    # Join matching doors across child seams, once per undirected edge.
    joins =
      for {x, y} = a <- ports,
          {b, axis} <- [{{x + 1, y}, x}, {{x, y + 1}, y}],
          rem(axis, child_size) == child_size - 1,
          b in ports,
          do: {a, b, 1}

    summarize(edges ++ joins, child_size * template_size)
  end

  # Keep all reachable boundary pairs, including pairs on the same side.
  defp summarize(edges, size) do
    graph =
      Enum.reduce(edges, %{}, fn {a, b, distance}, graph ->
        graph
        |> Map.update(a, [{b, distance}], &[{b, distance} | &1])
        |> Map.update(b, [{a, distance}], &[{a, distance} | &1])
      end)

    last = size - 1

    rim =
      for {x, y} = pos <- Map.keys(graph),
          x in [0, last] or y in [0, last],
          into: MapSet.new(),
          do: pos

    for a <- rim,
        {b, distance} <- distances(:gb_sets.singleton({0, a}), graph, %{}),
        a < b,
        b in rim,
        do: {a, b, distance}
  end

  defp distances(queue, graph, seen) do
    if :gb_sets.is_empty(queue) do
      seen
    else
      {{distance, pos}, queue} = :gb_sets.take_smallest(queue)

      visit(pos, distance, queue, graph, seen)
    end
  end

  defp visit(pos, _distance, queue, graph, seen) when is_map_key(seen, pos) do
    distances(queue, graph, seen)
  end

  defp visit(pos, distance, queue, graph, seen) do
    queue =
      Enum.reduce(Map.fetch!(graph, pos), queue, fn {next, weight}, queue ->
        :gb_sets.add({distance + weight, next}, queue)
      end)

    distances(queue, graph, Map.put(seen, pos, distance))
  end

  def expand(grid, templates, size) do
    for {{x, y}, type} <- grid,
        {{dx, dy}, child} <- Map.fetch!(templates, type) do
      {{x * size + dx, y * size + dy}, child}
    end
  end

  def input(filename) do
    filename
    |> File.read!()
    |> String.split("\n\n\n", trim: true)
    |> Enum.map(&parse_room/1)
  end

  defp parse_room(room) do
    [header, recursive, mundane] = String.split(room, "\n\n", trim: true)
    [_, name] = Regex.run(~r/^Room "([^"]+)":$/, header)
    {name, parse_grid(recursive), parse_grid(mundane)}
  end

  defp parse_grid(grid) do
    for {row, y} <- Enum.with_index(String.split(grid, "\n", trim: true)),
        {tile, x} <- Enum.with_index(String.graphemes(row)),
        do: {{x, y}, tile}
  end
end
