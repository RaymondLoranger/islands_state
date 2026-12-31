# Islands State

A functional state machine struct and functions for the _Game of Islands_.

*Based on the book [Functional Web Development with Elixir, OTP, and Phoenix](https://pragprog.com/titles/lhelph/functional-web-development-with-elixir-otp-and-phoenix/) by Lance Halvorsen.*

## Installation

Add `islands_state` to your list of dependencies in `mix.exs`:

```elixir
def deps do
  [
    {:islands_state, "~> 0.1.36"}
  ]
end
```

## Usage

Create an initial state struct with `Islands.State.new/0` and validate state
transitions with `Islands.State.check/2`:

```elixir
alias Islands.State

state = State.new()
{:ok, state} = State.check(state, :add_player)
{:ok, state} = State.check(state, {:position_all_islands, :player1})
{:ok, state} = State.check(state, {:set_islands, :player1})
{:ok, state} = State.check(state, {:position_all_islands, :player2})
{:ok, state} = State.check(state, {:set_islands, :player2})
# state.game_state => :player1_turn
```
