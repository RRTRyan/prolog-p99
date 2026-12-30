:- set_prolog_flag(occurs_check,true).
:- [p04].

% --- Peano <-> decimal helpers (test only) ---
of_peano(0, 0).
of_peano(s(P), N) :- of_peano(P, N0), N is N0 + 1.

to_peano(0, 0).
to_peano(N, s(P)) :- N > 0, N1 is N - 1, to_peano(N1, P).

% --- basic functionality ---
test_len(L, Expected) :-
    (   my_length(L, N), of_peano(N, Expected)
    ->  format("my_length(~w) = ~d  OK~n", [L, Expected])
    ;   format("my_length(~w) = ~d  FAIL~n", [L, Expected])
    ).

:- test_len([], 0).
:- test_len([a], 1).
:- test_len([a,b], 2).
:- test_len([a,b,c], 3).
:- test_len([1,2,3,4,5], 5).
:- test_len([a,a,a,a,a,a,a,a], 8).

% --- types: output is a Peano nat ---
test_types(L) :-
    (   my_length(L, N), of_peano(N, _)
    ->  format("types(~w)  OK~n", [L])
    ;   format("types(~w)  FAIL~n", [L])
    ).

:- test_types([]).
:- test_types([a,b,c]).

% --- groundness: output is ground ---
test_ground(L) :-
    (   my_length(L, N), ground(N)
    ->  format("ground(~w)  OK~n", [L])
    ;   format("ground(~w)  FAIL~n", [L])
    ).

:- test_ground([]).
:- test_ground([a,b,c]).

% --- uniqueness: one count per list ---
test_unique(L) :-
    findall(N, my_length(L, N), Ns),
    (   Ns = [N], of_peano(N, D), length(L, D)
    ->  format("unique(~w) = ~d  OK~n", [L, D])
    ;   format("unique(~w)  FAIL (got ~w)~n", [L, Ns])
    ).

:- test_unique([]).
:- test_unique([a]).
:- test_unique([a,b,c,d]).

% --- existence: every list has a count ---
test_existence(L) :-
    (   my_length(L, _)
    ->  format("existence(~w)  OK~n", [L])
    ;   format("existence(~w)  FAIL~n", [L])
    ).

:- test_existence([]).
:- test_existence([x,y]).
:- test_existence([1,2,3,4]).

% --- equivalence with the library/ISO length/2 (decimal) ---
test_equiv(L) :-
    (   my_length(L, N), of_peano(N, D), length(L, D)
    ->  format("length_equiv(~w,~d)  OK~n", [L, D])
    ;   format("length_equiv(~w)  FAIL~n", [L])
    ).

:- test_equiv([]).
:- test_equiv([a]).
:- test_equiv([a,b,c,d,e]).

% --- converse: a decimal count builds the same Peano count ---
test_to_peano(D) :-
    length(L, D),
    to_peano(D, P),
    (   my_length(L, P)
    ->  format("to_peano(~d)  OK~n", [D])
    ;   format("to_peano(~d)  FAIL~n", [D])
    ).

:- test_to_peano(0).
:- test_to_peano(1).
:- test_to_peano(4).

:- halt.
