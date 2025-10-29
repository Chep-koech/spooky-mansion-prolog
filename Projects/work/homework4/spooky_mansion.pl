% Dynamic predicates so we can update them during the game
:- dynamic(has/1).
:- dynamic(location/1).
:- dynamic(contains/2).

% Rooms (just for reference, not required in the actual code)
room(dungeon).
room(crypt).
room(basement).
room(graveyard).
room(garden).
room(church).
room(hall).
room(kitchen).
room(shed).
room(gate).
room(lab).
room(tower).
room(diningroom).
room(nowhere).  % Fake room where things go when taken

% Things to collect
thing(message).
thing(code).
thing(key).

% Edges between rooms (undirected connections)
edge(dungeon, crypt).
edge(crypt, basement).
edge(graveyard, crypt).
edge(garden, graveyard).
edge(church, garden).
edge(garden, shed).
edge(basement, hall).
edge(garden, hall).
edge(gate, hall).
edge(kitchen, hall).
edge(kitchen, diningroom).
edge(tower, diningroom).
edge(hall, tower).
edge(lab, tower).
edge(shed, basement).

% Initial locations of things
contains(lab, message).
contains(dungeon, code).
contains(church, key).

% Initial player state
has(false).            % Player starts with no items
location(kitchen).     % Player starts in the kitchen

% Win condition: when the player has all items and is at the gate
win :-
    has(message),
    has(code),
    has(key),
    location(gate),
    format('You are free of the spooky mansion!~n').

% Move the player if there is an edge between rooms
move(X) :-
    canmove(X) -> (
        retract(location(_)),
        assertz(location(X)),
        format('Moved to ~w.~n', [X])
    ); format('Cannot move to ~w.~n', [X]).

% Can move between two directly connected rooms
canmove(X) :- 
    location(Y), 
    (edge(X, Y); edge(Y, X)).

% Take an item if the player is in the room containing it
take(X) :-
    location(Y),
    contains(Y, X) -> (
        assertz(has(X)),
        retract(contains(Y, X)),
        assertz(contains(nowhere, X)),
        format('Took the ~w.~n', [X])
    ); format('No ~w here.~n', [X]).

% Pathfinding: find a path from the current location to a destination
find_path(Start, End, Path) :- 
    travel(Start, End, [Start], Path).

travel(End, End, Visited, Path) :- 
    reverse(Visited, Path).
travel(Current, End, Visited, Path) :-
    (edge(Current, Next); edge(Next, Current)),
    \+ member(Next, Visited), 
    travel(Next, End, [Next|Visited], Path).

% Move along the path and take an item when you arrive at the destination
move_to_collect(Item) :-
    contains(Room, Item),
    location(Current),
    find_path(Current, Room, Path),
    move_along_path(Path),
    take(Item).

move_along_path([]).
move_along_path([Current|Rest]) :-
    move(Current),
    move_along_path(Rest).

% Main play loop to collect all items and move to the gate
play :-
    move_to_collect(key),
    move_to_collect(code),
    move_to_collect(message),
    move_to_gate.

move_to_gate :-
    location(Current),
    find_path(Current, gate, Path),
    move_along_path(Path),
    win.

% Clean up (reset) the game state
cleanup :-
    retractall(has(_)),
    retractall(location(_)),
    assertz(location(kitchen)),
    assertz(has(false)),
    retractall(contains(nowhere, _)),
    assertz(contains(lab, message)),
    assertz(contains(dungeon, code)),
    assertz(contains(church, key)),
    format('Game has been reset.~n').
