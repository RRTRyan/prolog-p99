:- set_prolog_flag(occurs_check,true).
:- [p17].

to_peano(0, 0).
to_peano(N, s(P)) :- N > 0, M is N - 1, to_peano(M, P).

test_split(L, K, E1, E2) :-
    to_peano(K, N),
    (   split(L, N, L1, L2), L1 == E1, L2 == E2
    ->  format("split(~w,~w) = ~w, ~w  OK~n", [L, K, E1, E2])
    ;   format("split(~w,~w) = ~w, ~w  FAIL~n", [L, K, E1, E2])
    ).

:- test_split([a,b,c,d,e,f,g,h,i,k], 3, [a,b,c], [d,e,f,g,h,i,k]).
:- test_split([a,b], 0, [], [a,b]).
:- test_split([a,b], 2, [a,b], []).
:- test_split([], 0, [], []).

test_fail(L, K) :-
    to_peano(K, N),
    (   \+ split(L, N, _, _)
    ->  format("split(~w,~w) fails  OK~n", [L, K])
    ;   format("split(~w,~w) should fail  FAIL~n", [L, K])
    ).

:- test_fail([a,b], 3).                 % N > length: existence needs N =< lh(L)

test_unique(L, K) :-
    to_peano(K, N),
    findall(L1-L2, split(L, N, L1, L2), Rs),
    (   length(Rs, 1)
    ->  format("unique(~w,~w)  OK~n", [L, K])
    ;   format("unique(~w,~w)  FAIL~n", [L, K])
    ).

:- test_unique([a,b,c,d], 2).

test_append(L, K) :-
    to_peano(K, N),
    (   split(L, N, L1, L2), append(L1, L2, L3), L3 == L, length(L1, K)
    ->  format("append + length (~w,~w)  OK~n", [L, K])
    ;   format("append + length (~w,~w)  FAIL~n", [L, K])
    ).

:- test_append([a,b,c,d,e], 2).

% Converse: from append, split with N = lh(L1)
test_converse(L1, L2) :-
    append(L1, L2, L), length(L1, K), to_peano(K, N),
    (   split(L, N, L1, L2)
    ->  format("converse(~w,~w)  OK~n", [L1, L2])
    ;   format("converse(~w,~w)  FAIL~n", [L1, L2])
    ).

:- test_converse([a,b], [c]).

% Mode split(-,+,+,+): builds L
test_build :-
    (   split(L, s(s(0)), [a,b], [c]), L == [a,b,c]
    ->  writeln('split(L,2,[a,b],[c]) gives [a,b,c]  OK')
    ;   writeln('split(L,2,[a,b],[c])  FAIL')
    ).

:- test_build.

test_ground(L) :-
    (   split(L, s(0), L1, L2), ground(L1-L2), is_list(L1), is_list(L2)
    ->  format("types_ground(~w)  OK~n", [L])
    ;   format("types_ground(~w)  FAIL~n", [L])
    ).

:- test_ground([a,b]).

:- halt.
