# Manual Test Cases

Run the program in EMU8086 and enter the inputs below (10 voters, 3 candidates).
Tick each box once the actual result matches the expected result.

## Input validation

| # | Input at a prompt | Expected result | Pass |
|---|-------------------|-----------------|------|
| 1 | `0` | `Invalid Vote - Try Again`, same voter asked again | [ ] |
| 2 | `4` | `Invalid Vote - Try Again`, same voter asked again | [ ] |
| 3 | `a` (letter) | `Invalid Vote - Try Again`, same voter asked again | [ ] |
| 4 | `7` then `2` | Rejected once, then accepted; voter number does not advance on the invalid entry | [ ] |
| 5 | `1`, `2` or `3` | Accepted, next voter is prompted | [ ] |

## Winner logic (10 votes in total)

| # | Votes (C1 / C2 / C3) | Example input order | Expected announcement | Pass |
|---|----------------------|---------------------|-----------------------|------|
| 6 | 10 / 0 / 0 | `1` x10 | `WINNER:` Candidate 1 | [ ] |
| 7 | 5 / 3 / 2 | `1 1 1 1 1 2 2 2 3 3` | `WINNER:` Candidate 1 | [ ] |
| 8 | 2 / 5 / 3 | `1 1 2 2 2 2 2 3 3 3` | `WINNER:` Candidate 2 | [ ] |
| 9 | 2 / 3 / 5 | `1 1 2 2 2 3 3 3 3 3` | `WINNER:` Candidate 3 | [ ] |
| 10 | 4 / 4 / 2 | `1 1 1 1 2 2 2 2 3 3` | `IT IS A TIE between:` Candidates 1 and 2 | [ ] |
| 11 | 2 / 4 / 4 | `1 1 2 2 2 2 3 3 3 3` | `IT IS A TIE between:` Candidates 2 and 3 | [ ] |
| 12 | 4 / 2 / 4 | `1 1 1 1 2 2 3 3 3 3` | `IT IS A TIE between:` Candidates 1 and 3 | [ ] |

## Output format

| # | Check | Pass |
|---|-------|------|
| 13 | Candidate list shows numbers 1-3 with names before voting starts | [ ] |
| 14 | Voter number shown in the prompt counts 1 to 10 (including `10` with two digits) | [ ] |
| 15 | Results table totals add up to 10 | [ ] |
