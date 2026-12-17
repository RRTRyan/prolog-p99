:- set_prolog_flag(occurs_check,true).
:- multifile user:message_hook/3.
user:message_hook(redefined_procedure(static, _), warning, _).
:- ['../P22/p22'].   % range/3
:- ['../P19/p19'].   % nmod/3
:- ['../P31/p31'].   % is_prime/1
:- [p39].

to_peano(0, 0).
to_peano(N, s(P)) :- N > 0, M is N - 1, to_peano(M, P).
from_peano(0, 0).
from_peano(s(P), N) :- from_peano(P, M), N is M + 1.

check(Name, Goal) :-
    (   call(Goal) -> format("~w  OK~n", [Name]) ; format("~w  FAIL~n", [Name]) ).

pl(A, B, L) :- to_peano(A, PA), to_peano(B, PB), prime_list(PA, PB, PL), maplist(from_peano, PL, L).
ref_prime(N) :- N >= 2, \+ (between(2, N, D), D < N, N mod D =:= 0).

:- check('prime_list(10,40) = [11,13,17,19,23,29,31,37]', pl(10, 40, [11,13,17,19,23,29,31,37])).
:- check('prime_list(0,10) = [2,3,5,7]', pl(0, 10, [2,3,5,7])).
:- check('prime_list(24,28) = []', pl(24, 28, [])).
:- check('prime_list(7,7) = [7]', pl(7, 7, [7])).
:- check('prime_list(5,3) fails (empty range)', \+ pl(5, 3, _)).

% prime_list:member + uniqueness: exactly one answer, the reference primes
ref_ok :- \+ ( between(0, 12, A), between(A, 30, B),
               \+ ( findall(L, pl(A, B, L), [L0]),
                    findall(X, (between(A, B, X), ref_prime(X)), L0) ) ).
:- check('one answer equal to reference for 0 =< A =< B =< 30', ref_ok).

% filter_primes/2
fp_ok :- maplist(to_peano, [4,5,6,7,9,11], R), filter_primes(R, L), maplist(from_peano, L, [5,7,11]).
:- check('filter_primes([4,5,6,7,9,11]) = [5,7,11]', fp_ok).

:- halt.
