% project2.pl
% Commit 1: setup + constraint helpers

% Prevents "unknown procedure" errors if the facts file has none of these.
:- dynamic workstation_idle/2, avoid_workstation/2, avoid_shift/2.

shift(morning).
shift(evening).
shift(night).

% A station is active on a shift if it isn't listed as idle then.
active_station(Station, Shift) :-
    workstation(Station, _, _),
    shift(Shift),
    \+ workstation_idle(Station, Shift).

% An employee may be assigned to Station on Shift if neither
% the station nor the shift is one they avoid.
allowed(Employee, Station, Shift) :-
    employee(Employee),
    active_station(Station, Shift),
    \+ avoid_workstation(Employee, Station),
    \+ avoid_shift(Employee, Shift).

% Commit 2: assign each employee to exactly one allowed slot

assign([], []).
assign([E|Es], [a(E, Station, Shift)|As]) :-
    allowed(E, Station, Shift),
    assign(Es, As).
