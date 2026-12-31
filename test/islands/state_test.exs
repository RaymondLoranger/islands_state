defmodule Islands.StateTest do
  use ExUnit.Case, async: true

  alias Islands.State

  doctest State

  setup_all do
    initialized = State.new()
    {:ok, players_set} = State.check(initialized, :add_player)
    {:ok, player1_set} = State.check(players_set, {:set_islands, :player1})
    {:ok, player1_turn} = State.check(player1_set, {:set_islands, :player2})
    {:ok, player2_turn} = State.check(player1_turn, {:guess_coord, :player1})

    states = %{
      initialized: initialized,
      players_set: players_set,
      player1_set: player1_set,
      player1_turn: player1_turn,
      player2_turn: player2_turn
    }

    encoded =
      ~s<{"game_state":"initialized","player1_state":"islands_not_set","player2_state":"islands_not_set"}>

    decoded = %{
      "game_state" => "initialized",
      "player1_state" => "islands_not_set",
      "player2_state" => "islands_not_set"
    }

    %{json: %{encoded: encoded, decoded: decoded}, states: states}
  end

  describe "A state struct" do
    test "can be encoded by JSON", %{states: states, json: json} do
      assert JSON.encode!(states.initialized) == json.encoded
      assert JSON.decode!(json.encoded) == json.decoded
    end
  end

  describe "State.new/0" do
    test "returns initialized state struct" do
      assert State.new() ==
               %State{
                 game_state: :initialized,
                 player1_state: :islands_not_set,
                 player2_state: :islands_not_set
               }
    end
  end

  describe "State.check/2" do
    test "reacts to add player", %{states: states} do
      assert {:ok, state} = State.check(states.initialized, :add_player)
      assert state.game_state == :players_set
    end

    test "reacts to bad event", %{states: states} do
      assert State.check(states.initialized, :bad_event) == :error
    end

    test "reacts to position island", %{states: states} do
      state = states.players_set
      assert {:ok, ^state} = State.check(state, {:position_island, :player1})
      assert {:ok, ^state} = State.check(state, {:position_island, :player1})
      assert {:ok, ^state} = State.check(state, {:position_island, :player2})
      assert {:ok, ^state} = State.check(state, {:position_island, :player2})
      assert state.game_state == :players_set
      assert state.player1_state == :islands_not_set
      assert state.player2_state == :islands_not_set
    end

    test "reacts to position all islands", %{states: states} do
      state = states.players_set

      assert {:ok, ^state} =
               State.check(state, {:position_all_islands, :player1})

      assert {:ok, ^state} =
               State.check(state, {:position_all_islands, :player2})

      assert state.game_state == :players_set
      assert state.player1_state == :islands_not_set
      assert state.player2_state == :islands_not_set
    end

    test "rejects invalid player IDs", %{states: states} do
      state = states.players_set
      assert State.check(state, {:position_island, :player3}) == :error
      assert State.check(state, {:position_all_islands, :player3}) == :error
      assert State.check(state, {:set_islands, :player3}) == :error
    end

    test "reacts to set islands", %{states: states} do
      state = states.players_set
      assert {:ok, state} = State.check(state, {:set_islands, :player1})
      assert State.check(state, {:position_island, :player1}) == :error
      assert State.check(state, {:position_all_islands, :player1}) == :error
      assert {:ok, ^state} = State.check(state, {:set_islands, :player1})
      assert {:ok, state} = State.check(state, {:set_islands, :player2})
      assert State.check(state, :add_player) == :error
      assert State.check(state, {:set_islands, :player1}) == :error
      assert State.check(state, {:set_islands, :player2}) == :error
      assert State.check(state, {:position_island, :player1}) == :error
      assert State.check(state, {:position_island, :player2}) == :error
      assert state.game_state == :player1_turn
      assert state.player1_state == :islands_set
      assert state.player2_state == :islands_set
    end

    test "reacts to guess coord", %{states: states} do
      state = states.player1_turn
      assert State.check(state, {:guess_coord, :player2}) == :error
      assert {:ok, state} = State.check(state, {:guess_coord, :player1})
      assert state.game_state == :player2_turn
      assert {:ok, state} = State.check(state, {:guess_coord, :player2})
      assert state.game_state == :player1_turn
    end

    test "detects no win", %{states: states} do
      state = states.player1_turn
      assert {:ok, ^state} = State.check(state, {:win_check, :no_win})
      assert state.game_state == :player1_turn

      state = states.player2_turn
      assert {:ok, ^state} = State.check(state, {:win_check, :no_win})
      assert state.game_state == :player2_turn
    end

    test "detects win", %{states: states} do
      state = states.player1_turn
      assert {:ok, state} = State.check(state, {:win_check, :win})
      assert state.game_state == :game_over

      state = states.player2_turn
      assert {:ok, state} = State.check(state, {:win_check, :win})
      assert state.game_state == :game_over
    end

    test "reacts to stop", %{states: states} do
      state = states.player1_turn
      assert State.check(state, {:stop, :player2}) == :error
      assert {:ok, state} = State.check(state, {:stop, :player1})
      assert state.game_state == :game_over

      state = states.player2_turn
      assert State.check(state, {:stop, :player1}) == :error
      assert {:ok, state} = State.check(state, {:stop, :player2})
      assert state.game_state == :game_over
    end

    test "rejects events once game is over", %{states: states} do
      {:ok, game_over} = State.check(states.player2_turn, {:win_check, :win})
      assert game_over.game_state == :game_over
      assert State.check(game_over, :add_player) == :error
      assert State.check(game_over, {:position_island, :player1}) == :error
      assert State.check(game_over, {:set_islands, :player1}) == :error
      assert State.check(game_over, {:guess_coord, :player1}) == :error
      assert State.check(game_over, {:win_check, :no_win}) == :error
      assert State.check(game_over, {:stop, :player1}) == :error
    end
  end
end
