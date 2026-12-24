:- set_prolog_flag(occurs_check,true).
:- multifile user:message_hook/3.
user:message_hook(redefined_procedure(static, _), warning, _).
:- ['../P22/p22'].   % range/3
:- ['../P19/p19'].   % nmod/3
:- ['../P31/p31'].   % is_prime/1
:- ['../P40/p40'].   % goldbach/2
:- [p41].

to_peano(0, 0).
to_peano(N, s(P)) :- N > 0, M is N - 1, to_peano(M, P).
from_peano(0, 0).
from_peano(s(P), N) :- from_peano(P, M), N is M + 1.

check(Name, Goal) :-
    (   call(Goal) -> format("~w  OK~n", [Name]) ; format("~w  FAIL~n", [Name]) ).

triple([N,P,Q], [A,B,C]) :- from_peano(N, A), from_peano(P, B), from_peano(Q, C).
gl(A, B, L) :- to_peano(A, PA), to_peano(B, PB), goldbach_list(PA, PB, PL), maplist(triple, PL, L).
gl(A, B, Lim, L) :- to_peano(A, PA), to_peano(B, PB), to_peano(Lim, PLim),
                    goldbach_list(PA, PB, PLim, PL), maplist(triple, PL, L).

:- check('goldbach_list(9,20)',
         gl(9, 20, [[10,3,7],[12,5,7],[14,3,11],[16,3,13],[18,5,13],[20,3,17]])).
:- check('goldbach_list(0,5) = [[4,2,2]]', gl(0, 5, [[4,2,2]])).
:- check('goldbach_list(5,5) = []', gl(5, 5, [])).
:- check('goldbach_list(1,100,10) = [[98,19,79]]', gl(1, 100, 10, [[98,19,79]])).
:- check('goldbach_list(1,60,3) = [[12,5,7],[18,5,13],[24,5,19],[28,5,23],[30,7,23],[36,5,31],[38,7,31],[42,5,37],[48,5,43],[52,5,47],[54,7,47],[58,5,53],[60,7,53]]',
         gl(1, 60, 3, [[12,5,7],[18,5,13],[24,5,19],[28,5,23],[30,7,23],[36,5,31],[38,7,31],[42,5,37],[48,5,43],[52,5,47],[54,7,47],[58,5,53],[60,7,53]])).

% goldbach_list:sound/complete/uniqueness on 1..60
gl_ok :- findall(L, gl(1, 60, L), [L0]),
         forall(member([N,P,Q], L0), (N mod 2 =:= 0, N >= 4, P + Q =:= N)),
         forall((between(4, 60, N), N mod 2 =:= 0), memberchk([N,_,_], L0)).
:- check('one answer, sound and complete on 1..60', gl_ok).

% big_even/1
be_ok :- to_peano(6, P6), to_peano(2, P2), to_peano(7, P7),
         big_even(P6), \+ big_even(P2), \+ big_even(P7).
:- check('big_even(6), not 2, not 7', be_ok).

:- halt.
