% project2.pl
%
% Builds a work schedule: plan(Morning, Evening, Night), where each shift is a
% list of workstation(Station, Employees) terms.
%
% Expects a facts file (consulted separately) with:
%   employee/1, workstation/3, workstation_idle/2,
%   avoid_workstation/2, avoid_shift/2

% Stops "unknown procedure" errors if a facts file has none of these facts.
:- dynamic workstation_idle/2, avoid_workstation/2, avoid_shift/2.

% Basic helpers

shift(morning).
shift(evening).
shift(night).

% A station is active on a shift if it is not listed as idle then.
active_station(Station, Shift) :-
    workstation(Station, _, _),
    shift(Shift),
    \+ workstation_idle(Station, Shift).

% An employee may work Station on Shift if neither is on their avoid list.
allowed(Employee, Station, Shift) :-
    employee(Employee),
    active_station(Station, Shift),
    \+ avoid_workstation(Employee, Station),
    \+ avoid_shift(Employee, Shift).

% plan(-Plan)
%
% 1. List every active (shift, station) "slot", shift by shift.
% 2. Fill the slots one at a time, giving each between Min and Max
%    employees taken from the people not yet placed.
% 3. Every employee must be placed, so nobody is left over at the end.
% 4. Regroup the filled slots into plan(Morning, Evening, Night).


plan(plan(Morning, Evening, Night)) :-
    findall(E, employee(E), Employees),
    findall(slot(Shift, Station, Min, Max),
            (   shift(Shift),
                workstation(Station, Min, Max),
                \+ workstation_idle(Station, Shift)
            ),
            Slots),
    feasible(Slots, Employees),
    fill(Slots, Employees, Crews),
    shift_list(Crews, morning, Morning),
    shift_list(Crews, evening, Evening),
    shift_list(Crews, night, Night).

% fill(+Slots, +Unplaced, -Crews)
%
% Crews is a list of crew(Shift, Station, Workers), one per slot.
% Sizes are tried smallest first, and workers are taken in file order.

fill([], [], []).
fill([slot(Shift, Station, Min, Max)|Slots], Unplaced,
     [crew(Shift, Station, Workers)|Crews]) :-
    length(Unplaced, Available),
    Top is min(Max, Available),
    between(Min, Top, Size),
    pick(Size, Unplaced, Station, Shift, Workers, Left),
    feasible(Slots, Left),
    fill(Slots, Left, Crews).

% pick(+N, +List, +Station, +Shift, -Chosen, -Rest)
%
% Chooses N employees from List (keeping their order) who may work
% Station on Shift. Rest is everyone who was not chosen.

pick(0, List, _, _, [], List).
pick(N, [E|Es], Station, Shift, [E|Chosen], Rest) :-
    N > 0,
    allowed(E, Station, Shift),
    N1 is N - 1,
    pick(N1, Es, Station, Shift, Chosen, Rest).
pick(N, [E|Es], Station, Shift, Chosen, [E|Rest]) :-
    N > 0,
    pick(N, Es, Station, Shift, Chosen, Rest).

% feasible(+Slots, +Unplaced)
%
% A cheap check that lets the search give up early:
%  - the remaining slots can hold everyone left (and need no more
%    people than are left), and
%  - every person left can still work at least one remaining slot.

feasible(Slots, Unplaced) :-
    length(Unplaced, N),
    bounds(Slots, 0, 0, MinTotal, MaxTotal),
    MinTotal =< N,
    N =< MaxTotal,
    forall(member(E, Unplaced), has_slot(E, Slots)).

bounds([], Min, Max, Min, Max).
bounds([slot(_, _, Mn, Mx)|Slots], Min0, Max0, Min, Max) :-
    Min1 is Min0 + Mn,
    Max1 is Max0 + Mx,
    bounds(Slots, Min1, Max1, Min, Max).

has_slot(E, Slots) :-
    member(slot(Shift, Station, _, _), Slots),
    allowed(E, Station, Shift),
    !.

% shift_list(+Crews, +Shift, -Stations)
%
% Collects the crews for one shift as workstation(Station, Workers)
% terms. A station with nobody on it is left out.

shift_list(Crews, Shift, Stations) :-
    findall(workstation(Station, Workers),
            (   member(crew(Shift, Station, Workers), Crews),
                Workers \= []
            ),
            Stations).
