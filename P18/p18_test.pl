:- set_prolog_flag(occurs_check,true).
:- ['../P17/p17'].   % split/4
:- [p18].

to_peano(0, 0).
to_peano(N, s(P)) :- N > 0, M is N - 1, to_peano(M, P).

test_slice(L, I, K, Expected) :-
    to_peano(I, PI), to_peano(K, PK),
    (   slice(L, PI, PK, S), S == Expected
    ->  format("slice(~w,~w,~w) = ~w  OK~n", [L, I, K, Expected])
    ;   format("slice(~w,~w,~w) = ~w  FAIL~n", [L, I, K, Expected])
    ).

:- test_slice([a,b,c,d,e,f,g,h,i,k], 3, 7, [c,d,e,f,g]).
:- test_slice([a,b,c], 1, 3, [a,b,c]).
:- test_slice([a,b,c], 2, 2, [b]).
:- test_slice([a,b,c], 3, 2, []).          % K = I - 1: empty slice

test_fail(L, I, K) :-
    to_peano(I, PI), to_peano(K, PK),
    (   \+ slice(L, PI, PK, _)
    ->  format("slice(~w,~w,~w) fails  OK~n", [L, I, K])
    ;   format("slice(~w,~w,~w) should fail  FAIL~n", [L, I, K])
    ).

:- test_fail([a,b,c], 0, 2).                % positions start at 1
:- test_fail([a,b,c], 2, 5).                % K > length
:- test_fail([a,b,c], 3, 1).                % K < I - 1

test_unique(L, I, K) :-
    to_peano(I, PI), to_peano(K, PK),
    findall(S, slice(L, PI, PK, S), Ss),
    (   length(Ss, 1)
    ->  format("unique(~w,~w,~w)  OK~n", [L, I, K])
    ;   format("unique(~w,~w,~w)  FAIL~n", [L, I, K])
    ).

:- test_unique([a,b,c,d,e,f,g,h,i,k], 3, 7).

% Positional specification: S = [L_I, ..., L_K]
test_spec(L, I, K) :-
    to_peano(I, PI), to_peano(K, PK), slice(L, PI, PK, S),
    findall(E, (between(I, K, J), nth1(J, L, E)), Expected),
    (   S == Expected
    ->  format("positions spec (~w,~w,~w)  OK~n", [L, I, K])
    ;   format("positions spec (~w,~w,~w)  FAIL~n", [L, I, K])
    ).

:- test_spec([1,2,3,4,5,6,7,8], 2, 6).

% Converse: from a decomposition A ** S ** B
test_converse(A, S, B) :-
    append(S, B, R), append(A, R, L), length(A, NA), length(S, NS),
    I is NA + 1, K is NA + NS, to_peano(I, PI), to_peano(K, PK),
    (   slice(L, PI, PK, S)
    ->  format("converse(~w,~w,~w)  OK~n", [A, S, B])
    ;   format("converse(~w,~w,~w)  FAIL~n", [A, S, B])
    ).

:- test_converse([a,b], [c,d,e], [f]).

test_ground(L) :-
    (   slice(L, s(0), s(s(0)), S), ground(S), is_list(S)
    ->  format("types_ground(~w)  OK~n", [L])
    ;   format("types_ground(~w)  FAIL~n", [L])
    ).

:- test_ground([a,b,c]).

:- halt.
