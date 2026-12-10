defmodule Aoc.Day10 do
  @doc """
      iex> "priv/day10/example.txt" |> Aoc.Day10.input() |> Aoc.Day10.part1()
      48384
  """
  def part1(regions) do
    regions
    |> Enum.map(fn {graph, robots, shelters} ->
      robots
      |> Enum.map(fn robot ->
        shelters
        |> Enum.map(fn shelter ->
          case path = :digraph.get_short_path(graph, robot, shelter) do
            false ->
              0

            _ ->
              length(path) - 1
          end
        end)
        |> Enum.sum()
      end)
      |> Enum.sum()
    end)
    |> Enum.product()
  end

  @doc """
      iex> "priv/day10/example.txt" |> Aoc.Day10.input() |> Aoc.Day10.part2()
      11424
  """
  def part2(regions) do
    regions
    |> Enum.map(&minimum_broadcasts/1)
    |> Enum.product()
  end

  defp minimum_broadcasts({graph, robots, shelters}) do
    moves =
      Map.new(:digraph.vertices(graph), fn {x, y} = position ->
        neighbors = :digraph.out_neighbours(graph, position)

        steps =
          for next <- [{x + 1, y}, {x - 1, y}, {x, y + 1}, {x, y - 1}] do
            if next in neighbors, do: next, else: position
          end

        {position, List.to_tuple(steps)}
      end)

    distances = shelter_distances(graph, :queue.from_list(shelters), Map.new(shelters, &{&1, 0}))
    estimate = remaining_broadcasts(robots, distances)
    queue = :gb_sets.singleton({estimate, 0, robots})

    broadcast_search(queue, %{robots => 0}, moves, distances, MapSet.new(shelters))
  end

  defp shelter_distances(graph, queue, distances) do
    case :queue.out(queue) do
      {:empty, _queue} ->
        distances

      {{:value, position}, queue} ->
        distance = Map.fetch!(distances, position) + 1
        neighbors = :digraph.in_neighbours(graph, position)

        {queue, distances} =
          Enum.reduce(neighbors, {queue, distances}, fn neighbor, {queue, distances} ->
            if Map.has_key?(distances, neighbor) do
              {queue, distances}
            else
              {:queue.in(neighbor, queue), Map.put(distances, neighbor, distance)}
            end
          end)

        shelter_distances(graph, queue, distances)
    end
  end

  # A broadcast can reduce each robot's remaining distance by at most one.
  defp remaining_broadcasts(robots, distances) do
    Enum.reduce(robots, 0, fn position, longest ->
      max(longest, Map.fetch!(distances, position))
    end)
  end

  defp broadcast_search(queue, best, moves, distances, shelters) do
    {{estimate, negative_steps, robots}, queue} = :gb_sets.take_smallest(queue)
    steps = -negative_steps

    cond do
      steps != Map.fetch!(best, robots) ->
        broadcast_search(queue, best, moves, distances, shelters)

      estimate == steps and MapSet.new(robots) == shelters ->
        steps

      true ->
        next_steps = steps + 1

        {queue, best} =
          Enum.reduce(0..3, {queue, best}, fn direction, {queue, best} ->
            next =
              Enum.map(robots, fn position -> elem(Map.fetch!(moves, position), direction) end)

            if next_steps < Map.get(best, next, next_steps + 1) do
              priority = next_steps + remaining_broadcasts(next, distances)
              queue = :gb_sets.add({priority, -next_steps, next}, queue)
              {queue, Map.put(best, next, next_steps)}
            else
              {queue, best}
            end
          end)

        broadcast_search(queue, best, moves, distances, shelters)
    end
  end

  def input(filename) do
    filename
    |> File.read!()
    |> String.split(~r/\r?\n\r?\n/, trim: true)
    |> Enum.map(fn maze ->
      tiles = tiles(maze)

      {
        build_graph(tiles),
        for({position, "@"} <- tiles, do: position),
        for({position, "S"} <- tiles, do: position)
      }
    end)
  end

  def to_digraph(maze) do
    maze |> tiles() |> build_graph()
  end

  defp tiles(maze) do
    for {row, y} <- Enum.with_index(String.split(maze, ~r/\r?\n/, trim: true)),
        {tile, x} <- Enum.with_index(String.graphemes(row)),
        do: {{x, y}, tile}
  end

  defp build_graph(tiles) do
    graph = :digraph.new()

    for {position, tile} <- tiles, tile in [".", "@", "S"] do
      :digraph.add_vertex(graph, position, tile)
    end

    for {x, y} = cell <- :digraph.vertices(graph),
        neighbor <- [{x + 1, y}, {x, y + 1}],
        :digraph.vertex(graph, neighbor) != false do
      :digraph.add_edge(graph, cell, neighbor)
      :digraph.add_edge(graph, neighbor, cell)
    end

    graph
  end
end
