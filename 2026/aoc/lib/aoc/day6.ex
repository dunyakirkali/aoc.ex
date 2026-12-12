defmodule Aoc.Day6 do
  @moduledoc "Finds the center and coordinates of connected lights."

  @doc """
      iex> "priv/day6/example.txt" |> Aoc.Day6.input() |> Aoc.Day6.part1()
      6
  """
  def part1(graph) do
    neighbours =
      Map.new(:digraph.vertices(graph), fn vertex ->
        {vertex, :digraph.out_neighbours(graph, vertex)}
      end)

    {_distance, center} =
      neighbours
      |> Enum.map(fn {vertex, _neighbours} ->
        {eccentricity(neighbours, [vertex], MapSet.new([vertex]), 0), String.to_integer(vertex)}
      end)
      |> Enum.min(fn -> raise ArgumentError, "expected a non-empty graph" end)

    center
  end

  @doc """
  Finds the coordinates of a light using the puzzle or example anchor positions.

      iex> "priv/day6/example.txt" |> Aoc.Day6.input() |> Aoc.Day6.part2(7)
      "12,22"
  """
  def part2(graph, id) do
    neighbours =
      Map.new(:digraph.vertices(graph), fn vertex ->
        {vertex, MapSet.new(:digraph.out_neighbours(graph, vertex))}
      end)

    first_square = Enum.zip(find_square!(neighbours), [{0, 0}, {1, 0}, {1, 1}, {0, 1}])
    positions = place_squares(neighbours, [first_square], MapSet.new(), %{})
    match_anchors(positions, id)
  end

  defp match_anchors(positions, id) do
    origin = Map.fetch!(positions, "1")
    second_light = Map.fetch!(positions, "2")
    third_light = Map.fetch!(positions, "3")
    target = Map.fetch!(positions, to_string(id))

    case matching_orientations(origin, second_light, third_light) do
      [orientation] ->
        {x, y} = orient_point(target, origin, orientation)
        "#{x},#{y}"

      _ ->
        raise ArgumentError, "expected the fixed lights to identify one grid orientation"
    end
  end

  defp matching_orientations(origin, second_light, third_light) do
    for [anchor, second, third] <- [
          [{47, 30}, {29, 59}, {56, 35}],
          [{11, 20}, {10, 22}, {12, 20}]
        ],
        swap_axes <- [false, true],
        sign_x <- [-1, 1],
        sign_y <- [-1, 1],
        orientation = {anchor, swap_axes, sign_x, sign_y},
        orient_point(second_light, origin, orientation) == second,
        orient_point(third_light, origin, orientation) == third,
        do: orientation
  end

  defp orient_point(
         {x, y},
         {origin_x, origin_y},
         {{anchor_x, anchor_y}, swap_axes, sign_x, sign_y}
       ) do
    dx = x - origin_x
    dy = y - origin_y
    {dx, dy} = if swap_axes, do: {dy, dx}, else: {dx, dy}
    {anchor_x + sign_x * dx, anchor_y + sign_y * dy}
  end

  defp find_square!(neighbours) do
    Enum.find_value(neighbours, fn {a, adjacent} ->
      Enum.find_value(adjacent, &first_square_on_edge(neighbours, a, &1))
    end) || raise ArgumentError, "expected a grid with at least one square"
  end

  defp first_square_on_edge(neighbours, a, b) do
    case squares_on_edge(neighbours, a, b) do
      [{c, d} | _] -> [a, b, c, d]
      [] -> nil
    end
  end

  defp squares_on_edge(neighbours, a, b) do
    for d <- Map.fetch!(neighbours, a),
        d != b,
        c <- Map.fetch!(neighbours, b),
        c != a,
        MapSet.member?(Map.fetch!(neighbours, d), c),
        do: {c, d}
  end

  defp place_squares(_neighbours, [], _seen, positions), do: positions

  defp place_squares(neighbours, [square | pending], seen, positions) do
    key = square |> Enum.map(&elem(&1, 0)) |> Enum.sort()

    if MapSet.member?(seen, key) do
      place_squares(neighbours, pending, seen, positions)
    else
      place_squares(
        neighbours,
        adjacent_squares(neighbours, square) ++ pending,
        MapSet.put(seen, key),
        Map.merge(positions, Map.new(square))
      )
    end
  end

  defp adjacent_squares(neighbours, square) do
    for [{a, {ax, ay}}, {b, {bx, by}}, {c, _}, {d, {dx, dy}}] <-
          Enum.chunk_every(square ++ Enum.take(square, 3), 4, 1, :discard),
        {other_c, other_d} <- squares_on_edge(neighbours, a, b),
        other_c != c or other_d != d do
      # The adjacent square extends one step away from d across the edge a-b.
      offset_x = ax - dx
      offset_y = ay - dy

      [
        {a, {ax, ay}},
        {b, {bx, by}},
        {other_c, {bx + offset_x, by + offset_y}},
        {other_d, {ax + offset_x, ay + offset_y}}
      ]
    end
  end

  defp eccentricity(neighbours, frontier, visited, distance) do
    next =
      frontier
      |> Enum.flat_map(&Map.fetch!(neighbours, &1))
      |> MapSet.new()
      |> MapSet.difference(visited)

    case MapSet.to_list(next) do
      [] ->
        distance

      next_frontier ->
        eccentricity(neighbours, next_frontier, MapSet.union(visited, next), distance + 1)
    end
  end

  def input(filename) do
    filename
    |> File.read!()
    |> String.split("\n", trim: true)
    |> Enum.map(fn line ->
      [id, idss] =
        line
        |> String.split("-", trim: true)

      {id, String.split(idss, ",", trim: true)}
    end)
    |> Enum.reduce(:digraph.new(), &add_wires/2)
  end

  defp add_wires({from, ids}, graph) do
    Enum.reduce(ids, graph, fn to, graph ->
      :digraph.add_vertex(graph, from)
      :digraph.add_vertex(graph, to)
      :digraph.add_edge(graph, from, to)
      :digraph.add_edge(graph, to, from)
      graph
    end)
  end
end
