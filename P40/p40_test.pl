:- set_prolog_flag(occurs_check,true).
:- ['../P19/p19'].   % nmod/3, plus/3
:- ['../P31/p31'].   % is_prime/1
:- [p40].

to_peano(0, 0).
to_peano(N, s(P)) :- N > 0, M is N - 1, to_peano(M, P).
from_peano(0, 0).
from_peano(s(P), N) :- from_peano(P, M), N is M + 1.

check(Name, Goal) :-
    (   call(Goal) -> format("~w  OK~n", [Name]) ; format("~w  FAIL~n", [Name]) ).

gbach(N, L) :- to_peano(N, P), goldbach(P, PL), maplist(from_peano, PL, L).
ref_prime(N0) :- N is N0, N >= 2, \+ (between(2, N, D), D < N, N mod D =:= 0).

:- check('goldbach(28) = [5,23]', gbach(28, [5,23])).
:- check('goldbach(4) = [2,2]', gbach(4, [2,2])).
:- check('goldbach(100) = [3,97]', gbach(100, [3,97])).
:- check('goldbach(11) fails (11-2 = 9 not prime, no pair)', \+ gbach(11, _)).
:- check('goldbach(2) fails', \+ gbach(2, _)).

% goldbach:sound + minimality + uniqueness, on 0..80
sound_ok :- \+ ( between(0, 80, N), gbach(N, [P,Q]),
                 \+ ( P + Q =:= N, ref_prime(P), ref_prime(Q),
                      \+ (between(2, P, C), C < P, ref_prime(C), ref_prime(N - C)) ) ).
:- check('sound and minimal on 0..80', sound_ok).

uniq_ok :- \+ ( between(0, 80, N), findall(L, gbach(N, L), Ls), length(Ls, K), K > 1 ).
:- check('at most one answer on 0..80', uniq_ok).

% goldbach:complete: whenever a prime pair exists, an answer is found
comp_ok :- \+ ( between(0, 80, N), between(2, N, C), ref_prime(C), ref_prime(N - C),
                \+ gbach(N, _) ).
:- check('complete on 0..80', comp_ok).

% Goldbach's conjecture itself, for every even N in 4..100
conj_ok :- \+ ( between(2, 50, H), N is 2*H, \+ gbach(N, _) ).
:- check('every even N in 4..100 has a decomposition', conj_ok).

:- halt.
