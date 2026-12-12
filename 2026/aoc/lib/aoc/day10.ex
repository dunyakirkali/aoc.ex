defmodule Aoc.Day10 do
  @moduledoc "Routes robots to shelters, individually or by shared broadcasts."

  @doc """
      iex> "priv/day10/example.txt" |> Aoc.Day10.input() |> Aoc.Day10.part1()
      48384
  """
  def part1(regions) do
    regions
    |> Enum.map(fn {graph, robots, shelters} ->
      for robot <- robots, shelter <- shelters, reduce: 0 do
        total -> total + path_length(graph, robot, shelter)
      end
    end)
    |> Enum.product()
  end

  defp path_length(graph, robot, shelter) do
    case :digraph.get_short_path(graph, robot, shelter) do
      false -> 0
      path -> length(path) - 1
    end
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
    moves = Map.new(:digraph.vertices(graph), &{&1, broadcast_moves(graph, &1)})

    distances = shelter_distances(graph, :queue.from_list(shelters), Map.new(shelters, &{&1, 0}))
    estimate = remaining_broadcasts(robots, distances)
    queue = :gb_sets.singleton({estimate, 0, robots})

    broadcast_search(queue, %{robots => 0}, moves, distances, MapSet.new(shelters))
  end

  defp broadcast_moves(graph, {x, y} = position) do
    neighbors = :digraph.out_neighbours(graph, position)

    steps =
      for next <- [{x + 1, y}, {x - 1, y}, {x, y + 1}, {x, y - 1}] do
        if next in neighbors, do: next, else: position
      end

    List.to_tuple(steps)
  end

  defp shelter_distances(graph, queue, distances) do
    case :queue.out(queue) do
      {:empty, _queue} ->
        distances

      {{:value, position}, queue} ->
        distance = Map.fetch!(distances, position) + 1
        neighbors = :digraph.in_neighbours(graph, position)

        {queue, distances} =
          Enum.reduce(neighbors, {queue, distances}, &enqueue_neighbor(&1, &2, distance))

        shelter_distances(graph, queue, distances)
    end
  end

  defp enqueue_neighbor(neighbor, {queue, distances} = state, distance) do
    if Map.has_key?(distances, neighbor) do
      state
    else
      {:queue.in(neighbor, queue), Map.put(distances, neighbor, distance)}
    end
  end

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
          Enum.reduce(0..3, {queue, best}, fn direction, state ->
            next = Enum.map(robots, &elem(Map.fetch!(moves, &1), direction))
            enqueue_broadcast(next, next_steps, distances, state)
          end)

        broadcast_search(queue, best, moves, distances, shelters)
    end
  end

  defp enqueue_broadcast(next, steps, distances, {queue, best} = state) do
    if steps < Map.get(best, next, steps + 1) do
      priority = steps + remaining_broadcasts(next, distances)
      queue = :gb_sets.add({priority, -steps, next}, queue)
      {queue, Map.put(best, next, steps)}
    else
      state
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
