# Devlog

## 2026-12-11 06:34 PM CST

### Thoughts so far
I understand what the project's rules are, and I know what goals and
rules are in Prolog. What I struggle with is the syntax and how to turn
the rules into actual code, since I'm new to Prolog. After going through
some class notes and watching a few videos I started to become more
familiar with how to use Prolog.

I made my first commits through GitHub's web editor around Dec 7
10:12 PM CST, before I had a devlog, so those
commits came before this entry. They contained shift/1,
active_station/2 and allowed/3.


### Plan for this session
The first rule I want to target is "The schedule should not contain
workstations that are idle that shift." I don't need the min and max
values for this, only which stations exist and when they are idle.

If a workstation is idle at night, it should not appear in the night
list at all (not even as an empty entry).

To test it, I plan to write a small facts file with 3 stations and
7 employees, where station_c is idle at night and station_b is idle in
the evening. I will predict the output of `active_station(S, Sh)` first,
then run it and compare.

Prediction: It should show these 7 pairs in some order:

station_a: morning, evening, night
station_b: morning, night (evening is idle)
station_c: morning, evening (night is idle)

Other goals: finish plan/1, test with testing.pl, write the README.


## 2026-12-11 10:11 PM CST

### Session reflection

Code written this session: I wrote assign/2, valid_counts/1,
build_shift/3 and plan/1. I later
replaced all of them (see "Rewrite" below).

Test file attempt 1.: My first test file used made-up predicates
(station/1, assigned/3) and redefined active_station/2. It didn't
match the required predicates and would have overwritten my real code.
I rewrote it as facts only.

Error 1: file not found: `[project2].` gave "source_sink does not
exist" because SWI-Prolog was running in a different folder.
[How you fixed it.]

Error 2: backslashes: `['D:\Computer Science\project2.pl']` gave
"Unknown character escape". Backslash is an escape character in quoted
atoms, so paths need forward slashes.

Test result:`active_station(S, Sh)` returned 7 pairs: station_a
(morning, evening, night), station_b (morning, night), station_c
(morning, evening). The two idle pairs were missing, as intended.


Rewrite: the first approach was too slow. My first plan/1 used
assign/2 to give every employee any allowed slot, then valid_counts/1
to check min and max at the end. This works on a tiny file, but it was
checked against the provided sample inputs and never finished on
sample 1 (26 employees), because the number of possible assignments
is enormous and the counts were only checked after everything was
assigned. I replaced it with a version that fills one station/shift
at a time (fill/3 and pick/6), only tries crew sizes between the
minimum and maximum, and stops early when the people left can't fit
the remaining slots (feasible/2). The allowed/3 predicate from my
first commit is still the core check. 


What I learned:
- A station counts as active if Prolog can't prove it is idle, so
  nobody has to write a fact saying a station is active.
- my small test file passed, but the sample inputs showed the code was too slow.
- I tried to load my file with `['D:\Computer Science\project2.pl']`,
  the way Windows writes paths, and got "Unknown character escape".
  Inside quotes Prolog reads `\` as the start of an escape code, so
  `\C` looked like a broken one. Using `/` fixed it. Next time I'll
  write paths with forward slashes from the start.
  
Not finished / next session: 
- [Run plan(P), no_work and double_work on the sample inputs and write
  the results.]
- Fill in the README and confirm it runs on the cs1/cs2 machines.
- Commit the new project2.pl, tests/test1.pl and README, and make sure
  git status is clean before zipping.

## 2026-12-11 10:35 PM CST

### Session reflection
- I am unable to confirm it runs on the cs1/cs2 machines as my login is failing.
- Output for test 1: P = plan([workstation(1, [ulysses, bob]), workstation(2, [zoey, ximena, jack, harry, mira])], [workstation(1, [erica, tim]), workstation(2, [peter, larry, ginny, daniel, yusuf]), workstation(3, [frank])], [workstation(1, [walter, charlie]), workstation(2, [ophelia, venessa, sarah, ryan, quinn|…]), workstation(3, [iris])])
- [1] 52 ?- use_module(library(solution_sequences)).
true.

[1] 53 ?- forall(limit(300, plan(P)), (\+ no_work(P,_), \+ double_work(P,_))).
true.

[1] 54 ?- forall(limit(300, plan(P)), (\+ works_at(P,_,ophelia,1), \+ works_at(P,_,ophelia,3), \+ works_at(P,night,daniel,_), \+ works_at(P,morning,_,3))).
true.
- FInished writing the README file

#reflection
I should have started earlier so I could consult the TA/Professor about testing on the cs1/cs2 server :(
