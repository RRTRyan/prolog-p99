:- set_prolog_flag(occurs_check,true).
:- [p32].

to_peano(0, 0).
to_peano(N, s(P)) :- N > 0, M is N - 1, to_peano(M, P).
from_peano(0, 0).
from_peano(s(P), N) :- from_peano(P, M), N is M + 1.

check(Name, Goal) :-
    (   call(Goal) -> format("~w  OK~n", [Name]) ; format("~w  FAIL~n", [Name]) ).

g(A, B, D) :- to_peano(A, PA), to_peano(B, PB), gcd(PA, PB, PD), from_peano(PD, D).

:- check('gcd(36,63) = 9', g(36, 63, 9)).
:- check('gcd(63,36) = 9', g(63, 36, 9)).
:- check('gcd(0,0) = 0', g(0, 0, 0)).
:- check('gcd(7,0) = 7 (gcd:zero)', g(7, 0, 7)).
:- check('gcd(0,5) = 5', g(0, 5, 5)).
:- check('gcd(13,8) = 1', g(13, 8, 1)).

% gcd:existence/uniqueness/characterisation against the integer gcd on 0..15
all_pairs_ok :-
    \+ ( between(0, 15, A), between(0, 15, B),
         \+ ( findall(D, g(A, B, D), [D0]), D0 =:= gcd(A, B) ) ).
:- check('exactly one gcd, equal to integer gcd, on 0..15 x 0..15', all_pairs_ok).

% gcd:commutative
comm_ok :- \+ ( between(0, 12, A), between(0, 12, B), g(A, B, D1), \+ g(B, A, D1) ).
:- check('gcd commutative on 0..12', comm_ok).

% gcd:(div): the result divides both arguments
div_ok :- \+ ( between(1, 12, A), between(1, 12, B), g(A, B, D), \+ (A mod D =:= 0, B mod D =:= 0) ).
:- check('gcd divides both arguments on 1..12', div_ok).

:- halt.
