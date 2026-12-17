:- set_prolog_flag(occurs_check,true).
:- [p16].

to_peano(0, 0).
to_peano(N, s(P)) :- N > 0, M is N - 1, to_peano(M, P).

test_drop(L, K, Expected) :-
    to_peano(K, N),
    (   drop(L, N, R), R == Expected
    ->  format("drop(~w,~w) = ~w  OK~n", [L, K, Expected])
    ;   format("drop(~w,~w) = ~w  FAIL~n", [L, K, Expected])
    ).

:- test_drop([a,b,c,d,e,f,g,h,i,k], 3, [a,b,d,e,g,h,k]).
:- test_drop([], 3, []).
:- test_drop([a,b,c], 1, []).
:- test_drop([a,b,c], 2, [a,c]).
:- test_drop([a,b], 5, [a,b]).          % drop:short
:- test_drop([a,b,c], 3, [a,b]).        % drop:block with B = []

test_fail(L, K) :-
    to_peano(K, N),
    (   \+ drop(L, N, _)
    ->  format("drop(~w,~w) fails  OK~n", [L, K])
    ;   format("drop(~w,~w) should fail  FAIL~n", [L, K])
    ).

:- test_fail([a,b], 0).                 % N = 0 is not allowed

test_unique(L, K) :-
    to_peano(K, N),
    findall(R, drop(L, N, R), Rs),
    (   length(Rs, 1)
    ->  format("unique(~w,~w)  OK~n", [L, K])
    ;   format("unique(~w,~w)  FAIL~n", [L, K])
    ).

:- test_unique([a,b,c,d,e,f,g,h,i,k], 3).

% Characterisation: element at position i (1-based) is kept iff i mod N =\= 0
test_spec(L, K) :-
    to_peano(K, N), drop(L, N, R),
    findall(E, (nth1(I, L, E), I mod K =\= 0), Expected),
    (   R == Expected
    ->  format("positions spec drop(~w,~w)  OK~n", [L, K])
    ;   format("positions spec drop(~w,~w)  FAIL~n", [L, K])
    ).

:- test_spec([1,2,3,4,5,6,7,8,9,10,11], 4).
:- test_spec([1,2,3,4,5,6,7,8,9,10,11], 1).

test_member(L, K) :-
    to_peano(K, N), drop(L, N, R),
    (   forall(member(E, R), memberchk(E, L))
    ->  format("members of drop(~w,~w)  OK~n", [L, K])
    ;   format("members of drop(~w,~w)  FAIL~n", [L, K])
    ).

:- test_member([a,b,c,d,e], 2).

test_ground(L) :-
    (   drop(L, s(s(0)), R), ground(R), is_list(R)
    ->  format("types_ground(~w)  OK~n", [L])
    ;   format("types_ground(~w)  FAIL~n", [L])
    ).

:- test_ground([a,b,c]).

:- halt.
