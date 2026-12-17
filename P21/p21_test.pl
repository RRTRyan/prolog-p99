:- set_prolog_flag(occurs_check,true).
:- ['../P03/p03'].   % element_at/3
:- ['../P20/p20'].   % remove_at/4
:- [p21].

to_peano(0, 0).
to_peano(N, s(P)) :- N > 0, M is N - 1, to_peano(M, P).

test_ins(X, L, K, Expected) :-
    to_peano(K, PK),
    (   insert_at(X, L, PK, R), R == Expected
    ->  format("insert_at(~w,~w,~w) = ~w  OK~n", [X, L, K, Expected])
    ;   format("insert_at(~w,~w,~w) = ~w  FAIL~n", [X, L, K, Expected])
    ).

:- test_ins(alfa, [a,b,c,d], 2, [a,alfa,b,c,d]).
:- test_ins(alfa, [a,b,c,d], 1, [alfa,a,b,c,d]).
:- test_ins(alfa, [a,b,c,d], 5, [a,b,c,d,alfa]).
:- test_ins(alfa, [], 1, [alfa]).

test_fail(L, K) :-
    to_peano(K, PK),
    (   \+ insert_at(x, L, PK, _)
    ->  format("insert_at(x,~w,~w) fails  OK~n", [L, K])
    ;   format("insert_at(x,~w,~w) should fail  FAIL~n", [L, K])
    ).

:- test_fail([a,b], 0).
:- test_fail([a,b], 4).

test_unique(L, K) :-
    to_peano(K, PK),
    findall(R, insert_at(x, L, PK, R), Rs),
    (   length(Rs, 1)
    ->  format("unique(~w,~w)  OK~n", [L, K])
    ;   format("unique(~w,~w)  FAIL~n", [L, K])
    ).

:- test_unique([a,b,c], 2).

test_spec(X, L, K) :-
    to_peano(K, PK), insert_at(X, L, PK, R),
    (   remove_at(X, R, PK, L), element_at(X, R, PK),
        length(L, N), length(R, M), M =:= N + 1
    ->  format("spec insert_at(~w,~w,~w)  OK~n", [X, L, K])
    ;   format("spec insert_at(~w,~w,~w)  FAIL~n", [X, L, K])
    ).

:- test_spec(z, [a,b,c], 3).

test_ground(L) :-
    (   insert_at(z, L, s(0), R), ground(R), is_list(R)
    ->  format("types_ground(~w)  OK~n", [L])
    ;   format("types_ground(~w)  FAIL~n", [L])
    ).

:- test_ground([a,b]).

:- halt.
