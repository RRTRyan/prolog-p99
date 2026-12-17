:- set_prolog_flag(occurs_check,true).
:- ['../P03/p03'].   % element_at/3
:- [p20].

to_peano(0, 0).
to_peano(N, s(P)) :- N > 0, M is N - 1, to_peano(M, P).

test_rem(L, K, EX, ER) :-
    to_peano(K, PK),
    (   remove_at(X, L, PK, R), X == EX, R == ER
    ->  format("remove_at(~w,~w) = ~w, ~w  OK~n", [L, K, EX, ER])
    ;   format("remove_at(~w,~w) = ~w, ~w  FAIL~n", [L, K, EX, ER])
    ).

:- test_rem([a,b,c,d], 2, b, [a,c,d]).
:- test_rem([a,b,c,d], 1, a, [b,c,d]).
:- test_rem([a,b,c,d], 4, d, [a,b,c]).

test_fail(L, K) :-
    to_peano(K, PK),
    (   \+ remove_at(_, L, PK, _)
    ->  format("remove_at(~w,~w) fails  OK~n", [L, K])
    ;   format("remove_at(~w,~w) should fail  FAIL~n", [L, K])
    ).

:- test_fail([a,b], 0).
:- test_fail([a,b], 3).
:- test_fail([], 1).

test_unique(L, K) :-
    to_peano(K, PK),
    findall(X-R, remove_at(X, L, PK, R), Rs),
    (   length(Rs, 1)
    ->  format("unique(~w,~w)  OK~n", [L, K])
    ;   format("unique(~w,~w)  FAIL~n", [L, K])
    ).

:- test_unique([a,b,c,d], 3).

% Reverse mode: insert X at position K (used by P21)
test_insert :-
    (   findall(L, remove_at(alfa, L, s(s(0)), [a,b,c,d]), [L]), L == [a,alfa,b,c,d]
    ->  writeln('remove_at(alfa,L,2,[a,b,c,d]) gives L = [a,alfa,b,c,d]  OK')
    ;   writeln('remove_at(alfa,L,2,[a,b,c,d])  FAIL')
    ).

:- test_insert.

% Characterisation and links
test_spec(L, K) :-
    to_peano(K, PK), remove_at(X, L, PK, R),
    (   append(A, [X|B], L), append(A, B, R), length(A, N), N =:= K - 1,
        element_at(X, L, PK), length(L, LL), length(R, LR), LL =:= LR + 1
    ->  format("spec remove_at(~w,~w)  OK~n", [L, K])
    ;   format("spec remove_at(~w,~w)  FAIL~n", [L, K])
    ).

:- test_spec([a,b,c,d,e], 3).

test_ground(L) :-
    (   remove_at(X, L, s(0), R), ground(X-R), is_list(R)
    ->  format("types_ground(~w)  OK~n", [L])
    ;   format("types_ground(~w)  FAIL~n", [L])
    ).

:- test_ground([a,b]).

:- halt.
