# Design

Fill this in as you go. Your partner, future teammates, and the review bot read it
to learn where your project is headed. Replace each _italic prompt_.

## Target

Our game is about a wiener dog eating hotdogs to grow longer :D
Our dog will live in a nice grassy field, and should feel silly.

## Menu choices

Two items from two different groups (see the D4 guide's "The menu" tab).

| Item | Group | Done when (in your words) |
| --- | --- | --- |
| **Sound as code** | Content | Done when three distinct sound effects play with specific triggers through the game (for our instance, this is a sound when 1. the dog eats a hotdog 2. the dog hits a wall 3. the dog hits itself) |
| **Replays** | Systems | Done when a replay system is done, recording a player's movements through a game and a replay function perfectly emulates a player's previous gameplay, represented by matching each turn, the score, and where the game ends. |

## Words we use

Each word your project uses, what it means, and where it lives in code. A few are
already here from the starter; keep them accurate as you change things.

| Word | Meaning | In code |
| --- | --- | --- |
| cell | one square of the grid | `Vector2i` |
| session | one run at the game, from the first tick until it ends; owns the board and the dragon | `Session` in `core/session.gd` |
| tick | one step of the rules; the dragon moves one cell | `Session.tick()`, `Dragon.tick()` |
| tile kind | what a cell is made of, such as `floor` or `wall` | `Board.TILES`, `TILES` in `tools/build_art.py` |
| piece | one model in the kit: head, straight, turn, tail | `Kit.Piece`, `PIECES` in `tools/build_art.py` |
| replay | a demonstration of the exact previous moves made by the player | `Replay` in `core/replay.gd` |
| seed | a number used to recreate the same random game conditions | `seed_value` in `core/replay.gd` |
| turn | the recorded movement direction chosen by the player | `turns` in `core/replay.gd` |
| playback | the state of playing back the recorded movements at their original ticks | `start_playback()`, `play_current_tick()` in `core/replay.gd` |
| current tick | the current game step during replay | `current_tick` in `core/replay.gd` |
| _word_ | _meaning_ | _where_ |

## Where things live

_Where do the rules live, where does drawing happen, and how does an event get from
one to the other in your project?_
The rules for our game exist in the core folder. Each "thing" we have in our game has its rules laid out in its core file, such as board.gd, dragon.gd, food.gd, kit.gd, and `session.gd`.
The replay system in core as well, in `replay.gd`, where player movements and food locations are recorded.
The tests/ folder contains tests for our core game logic, helping us verify that the rules work correctly without running the full game.
Construction happens in both `build_art.py` and `build_sfx.py`. They're constructor files for both the art/visual portion and the audio portion, and the actual drawing itself happens in `app/main.gd` and `app/stage.gd`.
An event gets from one file to another through importing and signals. This is especially present in our sfx logic, where the signal from an event happening in `core/session.gd` travels to `app/main.gd` to actually play the sfx.

## Adding a tile kind

In order to make a new tile, you would have to access two files: `core/board.gd`, and `tools/build_art.py`. `board.gd` makes the rules for the tile, so here you would add your new tile to the `TILES` dictionary and then define its rules (if there are any special ones) in a function. This would be things like if a tile is solid (the player character can pass through it) or not.

## Patterns, and what they bought us

_Each pattern you used on purpose, where it is, and what it made easier (or harder).
Where a SOLID principle explains why it helped (for example, open/closed: a new tile
kind or powerup is added, not edited in), say which one._

Separation of Concerns: The core/ folder handles mechanics like movement, collisions, and food, while app/ handles input, visuals, and sound. The tests/ folder tests the core logic without needing to run the full game. This supports the Single Responsibility Principle (SRP) by giving each part of the project a focused job.

Observer Pattern: core/session.gd emits signals when food is eaten or the dragon hits a wall or itself, and app/main.gd listens to play the correct sound effects. This supports the Open/Closed Principle (OCP) because we can add new listeners without changing the existing session logic.

Command Pattern: We use a command-log approach for our replay system. core/replay.gd records the player's directions and the ticks when they were chosen. During playback, play_current_tick() sends those directions to the dragon at the correct times. We also save the random seed and food locations to recreate the same game conditions. This supports the Single Responsibility Principle (SRP) because the replay system manages recording and playback, while the dragon remains responsible for its own movement.

## One idea we carried over

_Pick one idea you used earlier this quarter in TypeScript (for example a Command queue,
a core kept apart from the framework, data-driven content, or a boundary gate) and
describe its transfer at three levels:_

- _**The problem:** what goes wrong without it, in any engine or language._
- _**The practice:** what we do about it, the same here as in our TypeScript Demos._
- _**The mechanism:** how Godot, GDScript, or Blender does it, and what changed from
  TypeScript (what got easier, what got harder, what we had to give up)._

  **Data-Driven Design:** Without data-driven design, code becomes extremely inefficient and repetitive. This can lead to smells like `shotgun surgery` and `divergent change`.
  **The Practice:** To actually implement data-driven design in things like our demos, we need to make data structures where a lot of data is repeated. Then, for functions with similar effects that are hard-coded, we would iterate over the data structure to grant those effects to each entry in the structure. Thus this creates a robust mechanism through which changing one small thing doesn't require adding code in lots of different places, and your code can actually handle variation.
  **The Mechanism:** Here, we used dictionaries to iterate, such as those in `core/board.gd` -> `build_art.py`. In TypeScript, it was similar but there is no actual dictionary keyword. Usually it would be arrays but the core mechanics are the same. For us, the way that this mechanism is presented in GDScript and Python is easier for us to parse mentally, because a lot of code written in Python is easier to at a glance read (more similar to plain English).

## Sources we relied on

Claims about how Godot or Blender behaves, checked against the documentation for the
versions we run (Godot 4.7, Blender 5.2). Add a row when a decision depends on one.

| Claim | Source (link) | How we checked it |
| --- | --- | --- |
| Synthesizing a sound and writing it to a file can be done with `struct` and `wave`/`wav`. | https://docs.python.org/3/library/struct.html & https://docs.python.org/3/library/wave.html | We created the sounds using the script and verified that the files existed (and were the right type/had all the right information) with `li`. |

| You can put text on the screen using `CanvasLayer` and `Label`. | https://docs.godotengine.org/en/4.7/classes/class_canvaslayer.html & https://docs.godotengine.org/en/stable/getting_started/first_3d_game/08.score_and_replay.html | We verified that the score label was displayed on the screen by previewing the game in `deno task preview` and looking at it. |

| You can add many different properties to a material with `PBR`. | https://docs.blender.org/manual/en/5.2/render/shader_nodes/shader/principled.html | We tested this by adding emissions to certain voxels (tested using the hotdog / food item) and then viewing the game in `deno task preview`.

| You can play wav files using `AudioStreamPlayer`. | https://docs.godotengine.org/en/4.7/classes/class_audiostreamplayer.html | We tested this by writing sound files using the above-mentioned `struct` and `wave`, then added event listeners to play the actual sounds, followed by viewing the game in `deno task preview`. |




