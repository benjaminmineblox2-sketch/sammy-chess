# SammyChess

A hand-written UCI chess engine in C++17, by Benjamin.

SammyChess is a personal engine built to be strong, fast, and useful for
analysis — including move-annotation symbols (`!!`, `!`, `!?`, `?!`, `?`, `??`)
in the style of Chess.com / Lichess game review. It speaks the
[UCI protocol](https://www.chessprogramming.org/UCI), so it plugs into chess
GUIs like [En Croissant](https://encroissant.org/) and can run as a
[Lichess bot](https://lichess.org/player/bots).

## Honest strength note

Let's be straight about this: **SammyChess will not beat Stockfish.**
Stockfish is one of the strongest chess engines in the world (rated around
3600+ Elo on engine rating lists) and represents years of work by a large
team plus massive automated testing. A hand-written alpha-beta engine like
this one is not in that league, and this README will never claim otherwise.

SammyChess's Elo is **unmeasured** until it is actually tested in engine-vs-engine
matches (for example with `cutechess-cli` against engines of known strength).
No number is claimed here because no measurement has been made yet.

The goal is different: a strong personal engine that Benjamin built and
understands end to end, that plays a serious game, analyses positions with
MultiPV lines, and explains moves with annotation symbols. If it one day gets
a measured rating, it will be published here with the test conditions.

## Features

- **Bitboard** board representation with fast legal move generation
  (verified with perft).
- **Alpha-beta search** with iterative deepening and aspiration windows.
- **Transposition table** (hash size settable via the UCI `Hash` option).
- **Quiescence search** so tactics at the horizon don't fool the evaluation.
- **Null-move pruning**, **late move reductions (LMR)**, futility / razoring
  style pruning, and move ordering (TT move, MVV-LVA captures, killers,
  history heuristic).
- **Tapered evaluation**: separate middlegame/endgame piece-square tables
  blended by game phase, plus mobility, pawn structure, king safety, and
  passed-pawn terms.
- **MultiPV** analysis (UCI `MultiPV` option) — see the top N lines, not
  just the best move.
- **Move annotation**: a custom `annotate` command that classifies a played
  move by centipawn loss versus the engine's best move and returns a symbol
  and label (see below).
- Standard UCI options: `Hash`, `Threads` (accepted for compatibility;
  search is currently single-threaded), `MultiPV`.
- Time management for `wtime`/`btime`/`winc`/`binc`, plus `go depth`,
  `go movetime`, and `go nodes`.

## Building

You need a C++17 compiler. No third-party libraries.

### Linux / macOS

```sh
./build.sh
```

That produces `./sammy-chess`. Equivalent manual command:

```sh
g++ -O3 -std=c++17 -march=native -pthread src/*.cpp -o sammy-chess
```

(Drop `-march=native` if your compiler/CPU doesn't support it, or if you want
a portable binary to share — `build.sh` already falls back automatically.)

### Windows

With MinGW-w64 `g++` on your PATH:

```bat
build.bat
```

That produces `sammy-chess.exe`. If you prefer MSVC, use CMake instead:

```bat
cmake -S . -B build
cmake --build build --config Release
```

The binary is then `build\Release\sammy-chess.exe`.

### CMake (any platform)

```sh
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build
```

Options: `-DSAMMY_NATIVE=OFF` disables `-march=native` (or `/arch:AVX2` on
MSVC) for a more portable binary.

## Using it in En Croissant

1. Build the engine (above) so you have `sammy-chess` / `sammy-chess.exe`.
2. In En Croissant, open **Engines** and add a new UCI engine pointing at
   that binary. Name it **SammyChess**.
3. Use it for analysis (MultiPV works) or to play against.

Full step-by-step, including options and troubleshooting:
[docs/GUI-SETUP.md](docs/GUI-SETUP.md).

The same binary works in any UCI GUI (Arena, Cute Chess, BanksiaGUI, ...).

## Playing on Lichess (as a bot)

SammyChess can play on Lichess as a **bot account** using the official
[lichess-bot](https://github.com/lichess-bot-devs/lichess-bot) bridge:

1. Create a separate Lichess account for the bot and upgrade it to a BOT
   account (Lichess requires this; bot accounts can only play other bots
   unless challenged appropriately, and are clearly marked).
2. Clone `lichess-bot`, put your bot's API token in its config, and point
   `engine.dir` / `engine.name` at your built `sammy-chess` binary with
   protocol `uci`.
3. Run `lichess-bot` and challenge other bots, or accept challenges.

**Fair play:** never use SammyChess (or any engine) to cheat in games against
humans on Lichess, Chess.com, or anywhere else. Engine use in human games is
banned on those sites and will get an account closed. Bot accounts and
analysis of your own finished games are the legitimate uses.

## Analysis: the `annotate` command

Beyond standard UCI, SammyChess understands an `annotate` command. Give it a
position and the move that was played, and it searches the position, compares
the played move against the best move, and classifies it by centipawn loss:

```
annotate fen rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1 move e2e4 depth 14
```

Real output (verified):

```
bestmove e2e4
bestscore cp 23
playedscore cp 23
cploss 0
symbol none
label Best
```

`web/analysis.html` builds this command for you and shows the symbol image
(from `assets/symbols/128x/`) on the board when you paste the output back.

### Annotation symbols

| Symbol | Meaning      | Rough idea                                   |
|--------|--------------|----------------------------------------------|
| `!!`   | Brilliant    | Best move, and the only good move / a sacrifice that works |
| `!`    | Good / best  | At or near the engine's best move            |
| `!?`   | Interesting  | Playable, creates chances, small loss        |
| *(none)* | OK / book  | Fine move, nothing special                   |
| `?!`   | Inaccuracy   | Noticeable centipawn loss                    |
| `?`    | Mistake      | Large centipawn loss                         |
| `??`   | Blunder      | Very large loss, or throws away a mate / allows mate |

The exact centipawn thresholds live in `src/annotate.cpp` and may be tuned as
the engine is tested — treat the table above as the meaning of the symbols,
not as fixed thresholds.

## Assets (symbols & pieces)

The `assets/` folder holds the images used by the web/analysis front-end:

```
assets/
  symbols/    Benjamin's symbol icons in 32x/ 64x/ 128x/ 256x/ 1024x/
              (brilliant, great_find, best, excellent, good, book,
               inaccuracy, mistake, blunder, missed_win, mate, ...)
  pieces/     Benjamin's piece sets: default/ (whitepawn.png, ...),
              Bubblegum/, Glass/, Wood/ (wp.png, bk.png, ...)
```

These are Benjamin's real files, included from his uploaded `chess.zip`.
Licensing of the images is unknown (provided by Benjamin) — check before
redistributing publicly. `web/analysis.html` displays the default pieces
(style selectable) and the 128x symbol for each classified move.

To use them elsewhere (for example in the `web/` front-end or your own page),
copy the whole `assets/symbols/` and `assets/pieces/` folders next to the
page/app that loads them, keeping the subfolder names (`32x`, `default`, ...)
intact, since the front-end references them by relative path. The engine
binary itself does not need the assets — they are purely for display.

## Tests

```sh
./tests/run_tests.sh
```

Builds the engine, runs the perft test, a UCI smoke test (handshake +
`go depth 10` from startpos), a mate-in-1 check (`bestmove a1a8`), and an
`annotate` smoke test. Prints `PASS`/`FAIL` per test.

A sample UCI session you can pipe into the engine is in
[`tests/uci_smoke.txt`](tests/uci_smoke.txt):

```sh
./sammy-chess < tests/uci_smoke.txt
```

## Project layout

```
sammy-chess/
  src/
    types.h        core types (Color, Piece, Move, bitboards)
    board.h/.cpp   position, move generation, make/unmake, perft
    eval.h/.cpp    tapered evaluation
    search.h/.cpp  alpha-beta search, TT, pruning, MultiPV
    annotate.h/.cpp move classification (!! ... ??)
    uci.cpp        UCI protocol loop (main)
  tests/
    run_tests.sh   build + smoke tests
    uci_smoke.txt  sample UCI session
  assets/
    symbols/       annotation symbol images
    pieces/        piece set images
  web/             analysis front-end
  docs/
    GUI-SETUP.md   En Croissant (and other GUI) setup
    GITHUB.md      how to publish this repo on GitHub
  build.sh         Linux/macOS build
  build.bat        Windows build (MinGW; MSVC/CMake noted inside)
  CMakeLists.txt   CMake build
```

## Publishing on GitHub

See [docs/GITHUB.md](docs/GITHUB.md) for the exact steps.

## License

MIT — see [LICENSE](LICENSE). Copyright (c) Benjamin.
