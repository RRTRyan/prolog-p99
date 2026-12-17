:- set_prolog_flag(occurs_check,true).
:- ['../P14/p14'].   % dupli/2
:- [p15].

to_peano(0, 0).
to_peano(N, s(P)) :- N > 0, M is N - 1, to_peano(M, P).

test_dupli(L, K, Expected) :-
    to_peano(K, N),
    (   dupli(L, N, R), R == Expected
    ->  format("dupli(~w,~w) = ~w  OK~n", [L, K, Expected])
    ;   format("dupli(~w,~w) = ~w  FAIL~n", [L, K, Expected])
    ).

:- test_dupli([a,b,c], 3, [a,a,a,b,b,b,c,c,c]).
:- test_dupli([], 3, []).
:- test_dupli([a,b], 0, []).
:- test_dupli([a,b], 1, [a,b]).

% Reverse mode dupli(-,+,+) with N >= 1 (termination:2)
test_rev(R, K, Expected) :-
    to_peano(K, N),
    (   findall(L, dupli(L, N, R), [L]), L == Expected
    ->  format("dupli(L,~w,~w) gives L = ~w  OK~n", [K, R, Expected])
    ;   format("dupli(L,~w,~w) gives L = ~w  FAIL~n", [K, R, Expected])
    ).

:- test_rev([a,a,a,b,b,b], 3, [a,b]).
:- ( to_peano(3, N), \+ dupli(_, N, [a,a,b])
   -> writeln('dupli(L,3,[a,a,b]) fails  OK') ; writeln('dupli(L,3,[a,a,b])  FAIL') ).

% The question of the problem: ?- dupli(X,3,Y). enumerates lists of every
% length: X = [], Y = [] ; X = [A], Y = [A,A,A] ; X = [A,B], Y = [A,A,A,B,B,B] ; ...
test_open :-
    to_peano(3, N),
    findall(X-Y, limit(3, dupli(X, N, Y)), Answers),
    (   Answers = [[]-[], [A]-[A1,A2,A3], [B,C]-[B1,B2,B3,C1,C2,C3]],
        A == A1, A == A2, A == A3, B == B1, B == B2, B == B3,
        C == C1, C == C2, C == C3
    ->  format("dupli(X,3,Y) first answers ~w  OK~n", [Answers])
    ;   format("dupli(X,3,Y) first answers ~w  FAIL~n", [Answers])
    ).

:- test_open.

test_unique(L, K) :-
    to_peano(K, N),
    findall(R, dupli(L, N, R), Rs),
    (   length(Rs, 1)
    ->  format("unique(~w,~w)  OK~n", [L, K])
    ;   format("unique(~w,~w)  FAIL~n", [L, K])
    ).

:- test_unique([a,b,c], 3).

test_length(L, K) :-
    to_peano(K, N),
    (   dupli(L, N, R), length(L, A), length(R, B), B =:= A*K
    ->  format("length ~w x ~w  OK~n", [L, K])
    ;   format("length ~w x ~w  FAIL~n", [L, K])
    ).

:- test_length([a,b,c], 3).
:- test_length([a,b,c], 0).

test_member(L, K) :-
    to_peano(K, N), dupli(L, N, R),
    (   forall(member(E, R), memberchk(E, L))
    ->  format("members of dupli(~w,~w) are in the list  OK~n", [L, K])
    ;   format("members of dupli(~w,~w)  FAIL~n", [L, K])
    ).

:- test_member([a,b,c], 2).

% Link with P14
test_p14(L) :-
    (   dupli(L, s(s(0)), R1), dupli(L, R2), R1 == R2
    ->  format("dupli(~w,2,R) = dupli(~w,R)  OK~n", [L, L])
    ;   format("dupli(~w,2,R) = dupli(~w,R)  FAIL~n", [L, L])
    ).

:- test_p14([a,b,c,c,d]).

test_ground(L) :-
    (   dupli(L, s(s(s(0))), R), ground(R), is_list(R)
    ->  format("types_ground(~w)  OK~n", [L])
    ;   format("types_ground(~w)  FAIL~n", [L])
    ).

:- test_ground([a,b]).

:- halt.
