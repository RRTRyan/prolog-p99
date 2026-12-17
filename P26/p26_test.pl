:- set_prolog_flag(occurs_check,true).
:- [p26].

to_peano(0, 0).
to_peano(N, s(P)) :- N > 0, M is N - 1, to_peano(M, P).

test_first(K, L, Expected) :-
    to_peano(K, PK),
    findall(C, combination(PK, L, C), Cs),
    (   Cs = [First|_], First == Expected
    ->  format("first combination(~w,~w) = ~w  OK~n", [K, L, Expected])
    ;   format("first combination(~w,~w) = ~w  FAIL~n", [K, L, Expected])
    ).

:- test_first(3, [a,b,c,d,e,f], [a,b,c]).

test_all(K, L, Expected) :-
    to_peano(K, PK),
    findall(C, combination(PK, L, C), Cs),
    (   Cs == Expected
    ->  format("all combination(~w,~w) = ~w  OK~n", [K, L, Expected])
    ;   format("all combination(~w,~w) = ~w  FAIL (got ~w)~n", [K, L, Expected, Cs])
    ).

:- test_all(2, [a,b,c], [[a,b],[a,c],[b,c]]).
:- test_all(0, [a,b], [[]]).
:- test_all(3, [a,b], []).
:- test_all(1, [], []).

% Number of solutions = binomial coefficient C(N,K)
test_count(K, N, Expected) :-
    to_peano(K, PK), numlist(1, N, L),
    aggregate_all(count, combination(PK, L, _), Count),
    (   Count =:= Expected
    ->  format("|combination(~w, ~w elements)| = ~w  OK~n", [K, N, Expected])
    ;   format("|combination(~w, ~w elements)| = ~w  FAIL (got ~w)~n", [K, N, Expected, Count])
    ).

:- test_count(3, 12, 220).
:- test_count(5, 10, 252).

% combination:characterisation: results are exactly the subsequences of
% length K; combination:types and ground
test_spec(K, L) :-
    to_peano(K, PK),
    findall(C, combination(PK, L, C), Cs),
    findall(S, (subseq(S, L), length(S, K)), Ss),
    msort(Cs, X), msort(Ss, X),
    forall(member(C, Cs), (is_list(C), length(C, K), ground(C))),
    format("spec combination(~w,~w)  OK~n", [K, L]), !.
test_spec(K, L) :- format("spec combination(~w,~w)  FAIL~n", [K, L]).

:- test_spec(2, [a,b,c,d]).
:- test_spec(3, [a,b,c,d,e]).

% el/3
test_el :-
    findall(X-R, el(X, [a,b,c], R), Rs),
    (   Rs == [a-[b,c], b-[c], c-[]]
    ->  writeln('el(X,[a,b,c],R)  OK')
    ;   writeln('el(X,[a,b,c],R)  FAIL')
    ).

:- test_el.

:- halt.
