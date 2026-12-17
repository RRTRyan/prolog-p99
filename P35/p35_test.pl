:- set_prolog_flag(occurs_check,true).
:- ['../P19/p19'].   % nmod/3, plus/3
:- ['../P31/p31'].   % is_prime/1
:- [p35].

to_peano(0, 0).
to_peano(N, s(P)) :- N > 0, M is N - 1, to_peano(M, P).
from_peano(0, 0).
from_peano(s(P), N) :- from_peano(P, M), N is M + 1.

check(Name, Goal) :-
    (   call(Goal) -> format("~w  OK~n", [Name]) ; format("~w  FAIL~n", [Name]) ).

pf(N, L) :- to_peano(N, P), prime_factors(P, PL), maplist(from_peano, PL, L).

ref_pf(N, L) :- ref_pf(N, 2, L).
ref_pf(N, D, L) :-
    (   N =:= 1 -> L = []
    ;   N mod D =:= 0 -> M is N // D, L = [D|L1], ref_pf(M, D, L1)
    ;   D1 is D + 1, ref_pf(N, D1, L)
    ).

:- check('prime_factors(315) = [3,3,5,7]', pf(315, [3,3,5,7])).
:- check('prime_factors(1) = []', pf(1, [])).
:- check('prime_factors(2) = [2]', pf(2, [2])).
:- check('prime_factors(64) = [2,2,2,2,2,2]', pf(64, [2,2,2,2,2,2])).
:- check('prime_factors(0) fails', \+ pf(0, _)).

% existence/uniqueness: exactly one answer, equal to the reference, for 1..60
ref_ok :- \+ ( between(1, 60, N), \+ ( findall(L, pf(N, L), [L0]), ref_pf(N, L0) ) ).
:- check('one answer equal to reference on 1..60', ref_ok).

% prime_factors:correctness: product, ascending, primes (Peano predicates)
corr_ok :- \+ ( between(1, 60, N), to_peano(N, P), prime_factors(P, L),
                \+ ( prod(L, P), ascending(L), forall(member(X, L), is_prime(X)) ) ).
:- check('prod/ascending/primes on 1..60', corr_ok).

% sdiv: smallest divisor >= 2
sd_ok :- to_peano(91, P), to_peano(2, D), sdiv(P, D, E), from_peano(E, 7).
:- check('sdiv(91,2) = 7', sd_ok).

% quot: exact division
q_ok :- to_peano(42, P), to_peano(6, D), quot(P, D, Q), from_peano(Q, 7).
:- check('quot(42,6) = 7', q_ok).

:- halt.
