# Design Notes

## Data layout

| Name | Type | Purpose |
|------|------|---------|
| `NUM_CANDIDATES`, `NUM_VOTERS` | `equ` constants | Resize the election |
| `cand1..cand3` | `db` strings | Candidate names, `$`-terminated for `int 21h / 09h` |
| `names` | `dw` array | Pointers to the name strings (parallel to `votes`) |
| `votes` | `db` array | One counter per candidate, initialised to 0 |
| `voter_num` | `db` | Current voter, shown in the prompt |
| `max_votes`, `winner_count` | `db` | Used by `declare_winner` |

`names[i]` and `votes[i]` describe the same candidate, so they are **parallel arrays**.
`names` holds WORD entries (offsets), so its index is multiplied by 2 (`shl bx, 1`).
`votes` holds BYTE entries, so it is indexed directly.

## Procedures

| Procedure | Job |
|-----------|-----|
| `show_candidates` | Print the numbered candidate list |
| `voting_loop` | Repeat `get_vote` once per voter and increment the chosen counter |
| `get_vote` | Read, validate and re-prompt; returns the 0-based index in `BX` |
| `show_results` | Print every name with its vote count |
| `declare_winner` | Find the maximum, then print all candidates that match it |
| `print_number` | Print `AL` (0-99) as decimal using `AAM` |

## Key techniques

1. **ASCII to number** - `sub al, 48` after reading a key with `int 21h / 01h`.
2. **1-based to 0-based** - `dec al` before using the choice as an array index.
3. **Validation without losing the turn** - `get_vote` loops on itself (`jmp retry`),
   so `voting_loop` only advances when a valid vote comes back.
4. **Protecting `CX`** - `push cx` / `pop cx` around `call get_vote` so the `loop`
   counter survives.
5. **Tie-aware winner search** - pass 1 finds the max (`jle`, so an equal value does not
   overwrite it), pass 2 counts how many candidates equal it, pass 3 prints them.
6. **Two-digit output** - `AAM` splits a value into tens (`AH`) and ones (`AL`).

## Possible extensions

- More candidates (extend `names` and `NUM_CANDIDATES`)
- WORD counters for more than 255 votes per candidate
- A "None of the above" option
