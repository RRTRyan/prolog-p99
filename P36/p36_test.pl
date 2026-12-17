:- set_prolog_flag(occurs_check,true).
:- multifile user:message_hook/3.
user:message_hook(redefined_procedure(static, _), warning, _).
:- ['../P04/p04'].   % my_length/2
:- ['../P09/p09'].   % pack/2
:- ['../P10/p10'].   % encode/2, decode/2, replicate/3
:- ['../P19/p19'].   % nmod/3
:- ['../P31/p31'].   % is_prime/1
:- ['../P35/p35'].   % prime_factors/2
:- [p36].

to_peano(0, 0).
to_peano(N, s(P)) :- N > 0, M is N - 1, to_peano(M, P).
from_peano(0, 0).
from_peano(s(P), N) :- from_peano(P, M), N is M + 1.

check(Name, Goal) :-
    (   call(Goal) -> format("~w  OK~n", [Name]) ; format("~w  FAIL~n", [Name]) ).

pair_int([P,M], [A,B]) :- from_peano(P, A), from_peano(M, B).
pfm(N, L) :- to_peano(N, P), prime_factors_mult(P, PL), maplist(pair_int, PL, L).

:- check('prime_factors_mult(315) = [[3,2],[5,1],[7,1]]', pfm(315, [[3,2],[5,1],[7,1]])).
:- check('prime_factors_mult(1) = []', pfm(1, [])).
:- check('prime_factors_mult(64) = [[2,6]]', pfm(64, [[2,6]])).
:- check('prime_factors_mult(0) fails', \+ pfm(0, _)).

% existence/uniqueness on 1..50
uniq_ok :- \+ ( between(1, 50, N), \+ findall(L, pfm(N, L), [_]) ).
:- check('exactly one answer on 1..50', uniq_ok).

% prime_factors_mult:expand: expanding gives prime_factors
exp_ok :- \+ ( between(1, 50, N), to_peano(N, P), prime_factors_mult(P, L),
               \+ ( prime_factors(P, F), expand(L, F) ) ).
:- check('expand(L) = prime_factors(N) on 1..50', exp_ok).

% prime_factors_mult:member: prime base, positive multiplicity
mem_ok :- \+ ( between(1, 50, N), to_peano(N, P), prime_factors_mult(P, L),
               member([X,M], L), \+ ( is_prime(X), M = s(_) ) ).
:- check('members are [prime, positive] on 1..50', mem_ok).

:- halt.
