:- set_prolog_flag(occurs_check,true).
:- multifile user:message_hook/3.
user:message_hook(redefined_procedure(static, _), warning, _).
:- ['../P04/p04'].   % my_length/2
:- ['../P09/p09'].   % pack/2
:- ['../P10/p10'].   % encode/2
:- ['../P19/p19'].   % nmod/3
:- ['../P31/p31'].   % is_prime/1
:- ['../P35/p35'].   % prime_factors/2, times/3
:- ['../P36/p36'].   % prime_factors_mult/2
:- [p37].

to_peano(0, 0).
to_peano(N, s(P)) :- N > 0, M is N - 1, to_peano(M, P).
from_peano(0, 0).
from_peano(s(P), N) :- from_peano(P, M), N is M + 1.

check(Name, Goal) :-
    (   call(Goal) -> format("~w  OK~n", [Name]) ; format("~w  FAIL~n", [Name]) ).

phi2(M, Phi) :- to_peano(M, PM), totient_phi_2(PM, PP), from_peano(PP, Phi).
ref_phi(M, Phi) :- aggregate_all(count, (between(1, M, R), gcd(R, M) =:= 1), Phi).

:- check('totient_phi_2(10) = 4', phi2(10, 4)).
:- check('totient_phi_2(1) = 1', phi2(1, 1)).
:- check('totient_phi_2(315) = 144', phi2(315, 144)).
:- check('totient_phi_2(0) fails', \+ phi2(0, _)).

% existence/uniqueness and agreement with the definition of phi (P34) on 1..60
ref_ok :- \+ ( between(1, 60, M), \+ ( findall(P, phi2(M, P), [P0]), ref_phi(M, P0) ) ).
:- check('one answer equal to Euler phi on 1..60', ref_ok).

% totient_phi_2:prime
prime_ok :- \+ ( between(2, 60, M), to_peano(M, PM), is_prime(PM),
                 \+ ( phi2(M, P), P =:= M - 1 ) ).
:- check('phi2(p) = p-1 for primes up to 60', prime_ok).

% power/3
pow_ok :- to_peano(3, X), to_peano(4, N), power(X, N, P), from_peano(P, 81).
:- check('power(3,4) = 81', pow_ok).

:- halt.
