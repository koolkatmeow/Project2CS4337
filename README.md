# CS4337 Project 2: Work Schedule Planner (Prolog)

Name: Katya Surapuraju

## Files

| File | Role |
|------|------|
| `project2.pl` | The solution. Defines `plan/1` and its helper predicates. |
| `devlog.md` | Development log (session entries, mistakes, and reflections). |
| `tests/test1.pl` | My own small facts file (7 employees, 3 stations, two idle shifts) for testing. Facts only, no rules. |
| `testing.pl` | Instructor-provided checking predicates (`no_work/2`, `double_work/2`, `works_at/4`). Not modified. |

`project2.pl` does not contain any facts of its own. It expects a separate
facts file (`employee/1`, `workstation/3`, `workstation_idle/2`,
`avoid_workstation/2`, `avoid_shift/2`) to be consulted with it.

## How to run

From the repository folder, start SWI-Prolog and consult a facts file and the
solution (either order works):

    swipl
    ?- [tests/test1].
    ?- [project2].
    ?- plan(P).

Press `;` to see more plans. To check a plan with the projects predicates:

    ?- [testing].
    ?- plan(P), no_work(P, W).        % expect false
    ?- plan(P), double_work(P, W).    % expect false

If no valid plan exists (for example, the minimums add up to more than the
number of employees), `plan(P)` fails.

## How it works

1. `plan/1` lists every active (shift, station) slot, shift by shift. A slot
   is a station that is not listed in `workstation_idle/2` for that shift.
2. `fill/3` fills the slots one at a time. For each slot it tries crew sizes
   from the station's minimum up to its maximum, and `pick/6` chooses that
   many people, in file order, from the employees not yet placed. It only
   picks employees who do not avoid that station or shift (`allowed/3`).
3. `feasible/2` prunes early. It checks that the remaining slots' minimums
   and maximums can still fit everyone left, and that each person left can
   still work some remaining slot.
4. Once every slot is filled and nobody is left over, `shift_list/3` regroups
   the crews into `plan(Morning, Evening, Night)`. A station with nobody on it
   is left out of the list.

Every employee is placed exactly once, which gives "exactly one workstation
for exactly one shift".

## Notes for the TA

- Tested with SWI-Prolog 9.0.4 on the five provided sample inputs, with the
  facts file loaded both before and after `project2.pl`. The first plan
  matches the sample output for samples 1, 3, 4 and 5, and sample 2 fails as
  expected. 
- Later plans (after the first) may appear in a different order than in the
  sample output, but all of them satisfy every rule.
- `:- dynamic` at the top of `project2.pl` stops "unknown procedure" errors
  when a facts file has no idle or avoid facts.
- Queries that have to try every possible plan (for example a `plan(P),
  works_at(...)` query that is false for all plans) can take a very long time
  on large inputs, because the number of valid plans is huge.
