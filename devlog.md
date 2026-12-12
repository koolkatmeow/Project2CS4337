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


