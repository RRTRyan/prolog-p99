:- set_prolog_flag(occurs_check,true).
:- [p14].

test_dupli(L, Expected) :-
    (   dupli(L, R), R == Expected
    ->  format("dupli(~w) = ~w  OK~n", [L, Expected])
    ;   format("dupli(~w) = ~w  FAIL~n", [L, Expected])
    ).

:- test_dupli([a,b,c,c,d], [a,a,b,b,c,c,c,c,d,d]).
:- test_dupli([], []).
:- test_dupli([x], [x,x]).

% Reverse mode (termination:2, uniqueness:2)
test_undupli(R, Expected) :-
    (   findall(L, dupli(L, R), [L]), L == Expected
    ->  format("dupli(L,~w) gives L = ~w  OK~n", [R, Expected])
    ;   format("dupli(L,~w) gives L = ~w  FAIL~n", [R, Expected])
    ).

:- test_undupli([a,a,b,b], [a,b]).
:- test_undupli([], []).

test_fail(L, R) :-
    (   \+ dupli(L, R)
    ->  format("dupli(~w,~w) fails  OK~n", [L, R])
    ;   format("dupli(~w,~w) should fail  FAIL~n", [L, R])
    ).

:- test_fail(_, [a,b]).
:- test_fail(_, [a]).
:- test_fail([a], [a]).

test_unique(L) :-
    findall(R, dupli(L, R), Rs),
    (   length(Rs, 1)
    ->  format("unique(~w)  OK~n", [L])
    ;   format("unique(~w)  FAIL~n", [L])
    ).

:- test_unique([a,b,c]).

test_length(L) :-
    (   dupli(L, R), length(L, N), length(R, M), M =:= 2*N
    ->  format("length doubles on ~w  OK~n", [L])
    ;   format("length doubles on ~w  FAIL~n", [L])
    ).

:- test_length([a,b,c,c,d]).
:- test_length([]).

test_member(L) :-
    dupli(L, R),
    (   forall(member(E, L), memberchk(E, R)), forall(member(E, R), memberchk(E, L))
    ->  format("same members ~w  OK~n", [L])
    ;   format("same members ~w  FAIL~n", [L])
    ).

:- test_member([a,b,c,c,d]).

test_ground(L) :-
    (   dupli(L, R), ground(R), is_list(R)
    ->  format("types_ground(~w)  OK~n", [L])
    ;   format("types_ground(~w)  FAIL~n", [L])
    ).

:- test_ground([a,b]).

:- halt.
