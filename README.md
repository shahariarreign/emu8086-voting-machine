# Electronic Voting Machine Simulation (EMU8086)

![Language](https://img.shields.io/badge/language-8086%20Assembly-blue) ![Emulator](https://img.shields.io/badge/emulator-EMU8086-green) ![License](https://img.shields.io/badge/license-MIT-lightgrey)

A simple digital election written in **8086 assembly language** for the EMU8086 emulator.
It shows the candidates, collects one validated vote per voter, tallies the results,
and announces the winner - or every candidate in a tie.

> Course project - Assembly Language

## Features

- Candidate list displayed with choice numbers before voting starts
- Fixed number of voters (default **10**) and candidates (default **3**), set as named constants
- Input validation: anything outside `1..NUM_CANDIDATES` prints `Invalid Vote - Try Again`
  and the **same voter** is prompted again
- Vote counters kept in a data-segment array, initialised to zero
- Results table with every candidate's vote count
- Winner declaration with **tie handling** (prints all candidates sharing the maximum)

## Concepts demonstrated

Strings - Arrays (parallel arrays) - Loops - Branching - Procedures

## How to run

1. Install the EMU8086 emulator (or use any 8086 assembler such as MASM/TASM with DOSBox).
2. Open `src/voting_machine.asm` in EMU8086.
3. Click **Compile**, then **Run**.
4. Enter a number between `1` and `3` for each voter.

## Sample run

```
===== ELECTRONIC VOTING MACHINE =====
Candidates:
1. Shahariar Mahmud
2. Anas Ahamed Sarker
3. Sameha Binte Chowdhury

Voter 1 - Cast your vote (1-3): 1
Voter 2 - Cast your vote (1-3): 7
Invalid Vote - Try Again
Voter 2 - Cast your vote (1-3): 2
...
========== RESULTS ==========
Shahariar Mahmud : 4
Anas Ahamed Sarker : 3
Sameha Binte Chowdhury : 3

WINNER: Shahariar Mahmud
```

## Project structure

```
emu8086-voting-machine/
|-- src/
|   `-- voting_machine.asm    # full program
|-- docs/
|   |-- DESIGN.md             # data layout, procedures, techniques
|   |-- TEST_CASES.md         # manual test checklist
|   `-- sample_output.txt
|-- README.md
|-- LICENSE
`-- .gitignore
```

## How it works

| Procedure | Responsibility |
|-----------|----------------|
| `show_candidates` | Print the numbered candidate list |
| `voting_loop` | Run `get_vote` once per voter and increment the chosen counter |
| `get_vote` | Read and validate input, re-prompt on bad input, return a 0-based index |
| `show_results` | Print each candidate with their total |
| `declare_winner` | Find the max, count how many share it, print the winner(s) |

Full details are in [docs/DESIGN.md](docs/DESIGN.md).

## Testing

There is no automated test runner for EMU8086, so the program is verified by hand.
See [docs/TEST_CASES.md](docs/TEST_CASES.md) for the checklist (valid votes, invalid input,
single winner, two-way tie, three-way tie).

## Customising

- **Voters:** change `NUM_VOTERS`
- **Candidates:** add a name string, add it to the `names` table, and update `NUM_CANDIDATES`
  (the `votes` array resizes automatically). Update the `(1-3)` text in `vote_msg`.

## Author

**Md. Shahariar Mahmud** - [GitHub](https://github.com/shahariarreign) - [LinkedIn](https://linkedin.com/in/md-shahariar-mahmud)

## License

Released under the [MIT License](LICENSE).
