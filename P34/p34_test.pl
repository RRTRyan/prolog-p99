:- set_prolog_flag(occurs_check,true).
:- multifile user:message_hook/3.
user:message_hook(redefined_procedure(static, _), warning, _).
:- ['../P19/p19'].   % nmod/3 (for is_prime)
:- ['../P31/p31'].   % is_prime/1
:- ['../P32/p32'].   % gcd/3
:- ['../P33/p33'].   % coprime/2
:- [p34].

to_peano(0, 0).
to_peano(N, s(P)) :- N > 0, M is N - 1, to_peano(M, P).
from_peano(0, 0).
from_peano(s(P), N) :- from_peano(P, M), N is M + 1.

check(Name, Goal) :-
    (   call(Goal) -> format("~w  OK~n", [Name]) ; format("~w  FAIL~n", [Name]) ).

phi(M, Phi) :- to_peano(M, PM), totient_phi(PM, PP), from_peano(PP, Phi).

ref_phi(M, Phi) :- aggregate_all(count, (between(1, M, R), gcd(R, M) =:= 1), Phi).

:- check('phi(10) = 4', phi(10, 4)).
:- check('phi(1) = 1', phi(1, 1)).
:- check('phi(0) = 0', phi(0, 0)).
:- check('phi(12) = 4', phi(12, 4)).

% existence/uniqueness/correctness against the integer definition on 0..30
ref_ok :- \+ ( between(0, 30, M), \+ ( findall(P, phi(M, P), [P0]), ref_phi(M, P0) ) ).
:- check('one result, equal to reference, on 0..30', ref_ok).

% totient_phi:leq
leq_ok :- \+ ( between(0, 30, M), phi(M, P), P > M ).
:- check('phi(m) =< m on 0..30', leq_ok).

% totient_phi:prime
prime_ok :- \+ ( between(2, 30, M), to_peano(M, PM), is_prime(PM),
                 \+ ( phi(M, P), P =:= M - 1 ) ).
:- check('phi(p) = p-1 for primes up to 30', prime_ok).

:- halt.
