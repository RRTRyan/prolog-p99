:- set_prolog_flag(occurs_check,true).
:- [p04].

% --- Peano helpers ---
to_peano(0, 0).
to_peano(N, s(P)) :- N > 0, M is N - 1, to_peano(M, P).

from_peano(0, 0).
from_peano(s(P), N) :- from_peano(P, M), N is M + 1.

peano_plus(0, Y, Y).
peano_plus(s(X), Y, s(Z)) :- peano_plus(X, Y, Z).

% --- Test my_length: basic functionality ---
test_len(L, Expected) :-
    (   my_length(L, N), from_peano(N, Expected)
    ->  format("my_length(~w) = ~w  OK~n", [L, Expected])
    ;   format("my_length(~w) = ~w  FAIL~n", [L, Expected])
    ).

test_len_fail(L, K) :-
    to_peano(K, N),
    (   \+ my_length(L, N)
    ->  format("my_length(~w,~w) fails  OK~n", [L, K])
    ;   format("my_length(~w,~w) should fail  FAIL~n", [L, K])
    ).

:- test_len([], 0).
:- test_len([a], 1).
:- test_len([a,b,c,d,e], 5).
:- test_len([[a,b],[c]], 2).
:- test_len_fail([a,b], 3).
:- test_len_fail([a,b], 1).

% --- Test generation mode: given N, build a list skeleton ---
test_gen(K) :-
    to_peano(K, N),
    (   my_length(L, N), length(L, K)
    ->  format("my_length(L,~w) gives ~w  OK~n", [K, L])
    ;   format("my_length(L,~w)  FAIL~n", [K])
    ).

:- test_gen(0).
:- test_gen(3).

% --- Test types: list(L) and nat(N) ---
test_types(L) :-
    (   my_length(L, N), is_list(L), from_peano(N, _)
    ->  format("types(~w)  OK~n", [L])
    ;   format("types(~w)  FAIL~n", [L])
    ).

:- test_types([]).
:- test_types([a,b,c]).

% --- Test ground: N is always ground (even if elements are not) ---
test_ground(L) :-
    (   my_length(L, N), ground(N)
    ->  format("ground(~w)  OK~n", [L])
    ;   format("ground(~w)  FAIL~n", [L])
    ).

:- test_ground([_, _, _]).
:- test_ground([a, _]).

% --- Test uniqueness: exactly one answer for a given list ---
test_unique(L) :-
    findall(N, my_length(L, N), Ns),
    (   length(Ns, 1)
    ->  format("unique(~w)  OK~n", [L])
    ;   format("unique(~w)  FAIL (got ~w)~n", [L, Ns])
    ).

:- test_unique([]).
:- test_unique([a,b,c]).

% --- Test agreement with the built-in length/2 ---
test_builtin(L) :-
    length(L, K),
    (   my_length(L, N), from_peano(N, K)
    ->  format("builtin(~w)  OK~n", [L])
    ;   format("builtin(~w)  FAIL~n", [L])
    ).

:- test_builtin([x,y,z,t]).
:- test_builtin([]).

% --- Test append: length(L1++L2) = length(L1) + length(L2) ---
test_append(L1, L2) :-
    append(L1, L2, L3),
    my_length(L1, N1), my_length(L2, N2), peano_plus(N1, N2, N),
    (   my_length(L3, N)
    ->  format("append(~w,~w)  OK~n", [L1, L2])
    ;   format("append(~w,~w)  FAIL~n", [L1, L2])
    ).

:- test_append([a,b], [c,d,e]).
:- test_append([], [a]).
:- test_append([a], []).

:- halt.
