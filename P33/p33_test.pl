:- set_prolog_flag(occurs_check,true).
:- ['../P32/p32'].   % gcd/3
:- [p33].

to_peano(0, 0).
to_peano(N, s(P)) :- N > 0, M is N - 1, to_peano(M, P).

check(Name, Goal) :-
    (   call(Goal) -> format("~w  OK~n", [Name]) ; format("~w  FAIL~n", [Name]) ).

cp(A, B) :- to_peano(A, PA), to_peano(B, PB), coprime(PA, PB).

:- check('coprime(35,64)', cp(35, 64)).
:- check('not coprime(36,63)', \+ cp(36, 63)).
:- check('coprime(1,0) (coprime:one)', cp(1, 0)).
:- check('not coprime(0,0)', \+ cp(0, 0)).
:- check('not coprime(5,0)', \+ cp(5, 0)).

% coprime:characterisation: agrees with "only common divisor is 1" on 0..14
char_ok :- \+ ( between(0, 14, A), between(0, 14, B),
                (cp(A, B) -> R = yes ; R = no),
                (\+ (between(2, 30, E), A mod E =:= 0, B mod E =:= 0) -> S = yes ; S = no),
                R \== S ).
:- check('characterisation on 0..14 x 0..14', char_ok).

% coprime:symmetric
sym_ok :- \+ ( between(0, 12, A), between(0, 12, B), cp(A, B), \+ cp(B, A) ).
:- check('symmetric on 0..12', sym_ok).

:- halt.
