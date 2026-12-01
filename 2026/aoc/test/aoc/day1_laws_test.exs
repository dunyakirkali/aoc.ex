# defmodule Aoc.Day1LawsTest do
#   use ExUnit.Case, async: true
#   use Lynx.Case
#
#   alias Aoc.Day1
#
#   test "the solver agrees with the model on distinct frequencies" do
#     input = [2, 3, 5, 7, 3, 5, 7, 5, 7, 7]
#     ascending = [{2, 1}, {3, 2}, {5, 3}, {7, 4}]
#
#     assert Day1.part1(input) == ranked_product(Enum.reverse(ascending))
#     assert Day1.part2(input) == ranked_product(ascending)
#   end
#
#   laws "ranked product model" do
#     law(empty_ranking,
#       expects: ranked_product([]) == 1,
#       proof: ~LEAN"rfl"
#     )
#
#     law(prefix_product(a, b, c, count_a, count_b, count_c, rest),
#       requires: is_integer(a) and is_integer(b) and is_integer(c) and is_list(rest),
#       expects:
#         ranked_product([{a, count_a}]) == a and
#           ranked_product([{a, count_a}, {b, count_b}]) == a * b and
#           ranked_product([{a, count_a}, {b, count_b}, {c, count_c} | rest]) == a * b * c,
#       proof: ~LEAN"""
#       simp [«prefix_product:requires/7»] at requires
#       have integerTerm (term : Lynx.Term)
#           (valid : Erlang.erlang.«is_integer/1» term = .ok Lynx.Term.true) :
#           ∃ n, term = .integer n := by
#         cases term <;> simp [Erlang.erlang.«is_integer/1», Lynx.Term.true] at valid ⊢
#       obtain ⟨a, rfl⟩ := integerTerm a requires.1.1.1
#       obtain ⟨b, rfl⟩ := integerTerm b requires.1.1.2
#       obtain ⟨c, rfl⟩ := integerTerm c requires.1.2
#       simp [«prefix_product:ensures/7», «ranked_product/1», Erlang.erlang.«==/2»]
#       """
#     )
#   end
#
#   defp ranked_product([{a, _}, {b, _}, {c, _} | _]), do: a * b * c
#   defp ranked_product([{a, _}, {b, _}]), do: a * b
#   defp ranked_product([{a, _}]), do: a
#   defp ranked_product([]), do: 1
# end
