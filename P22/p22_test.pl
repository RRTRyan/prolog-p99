:- set_prolog_flag(occurs_check,true).
:- [p22].

to_peano(0, 0).
to_peano(N, s(P)) :- N > 0, M is N - 1, to_peano(M, P).

from_peano(0, 0).
from_peano(s(P), N) :- from_peano(P, M), N is M + 1.

test_range(I, K, Expected) :-
    to_peano(I, PI), to_peano(K, PK),
    (   range(PI, PK, L), maplist(from_peano, L, NL), NL == Expected
    ->  format("range(~w,~w) = ~w  OK~n", [I, K, Expected])
    ;   format("range(~w,~w) = ~w  FAIL~n", [I, K, Expected])
    ).

:- test_range(4, 9, [4,5,6,7,8,9]).
:- test_range(0, 3, [0,1,2,3]).
:- test_range(5, 5, [5]).

test_fail(I, K) :-
    to_peano(I, PI), to_peano(K, PK),
    (   \+ range(PI, PK, _)
    ->  format("range(~w,~w) fails  OK~n", [I, K])
    ;   format("range(~w,~w) should fail  FAIL~n", [I, K])
    ).

:- test_fail(5, 3).

test_unique(I, K) :-
    to_peano(I, PI), to_peano(K, PK),
    findall(L, range(PI, PK, L), Ls),
    (   length(Ls, 1)
    ->  format("unique(~w,~w)  OK~n", [I, K])
    ;   format("unique(~w,~w)  FAIL~n", [I, K])
    ).

:- test_unique(2, 6).

% range:lh, range:member, range:types/ground
test_spec(I, K) :-
    to_peano(I, PI), to_peano(K, PK), range(PI, PK, L), length(L, Len),
    (   Len =:= K - I + 1, ground(L), is_list(L),
        forall(member(X, L), (from_peano(X, N), I =< N, N =< K)),
        forall(between(I, K, N), (to_peano(N, X), member(X, L)))
    ->  format("spec range(~w,~w)  OK~n", [I, K])
    ;   format("spec range(~w,~w)  FAIL~n", [I, K])
    ).

:- test_spec(3, 8).
:- test_spec(0, 0).

% seq/3
test_seq :-
    (   seq(s(0), s(s(0)), L), L == [s(0), s(s(0)), s(s(s(0)))]
    ->  writeln('seq(1,2) = [1,2,3]  OK')
    ;   writeln('seq(1,2)  FAIL')
    ).

:- test_seq.

:- halt.
