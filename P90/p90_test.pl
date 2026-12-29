:- set_prolog_flag(occurs_check,true).
:- [p90].

check(Name, Goal) :-
    (   call(Goal)
    ->  format("~w  OK~n", [Name])
    ;   format("~w  FAIL~n", [Name])
    ).

to_peano(0, 0).
to_peano(N, s(P)) :-
    N > 0,
    N1 is N - 1,
    to_peano(N1, P).

from_peano(0, 0).
from_peano(s(P), N) :-
    from_peano(P, N1),
    N is N1 + 1.

to_peano_list([], []).
to_peano_list([N|Ns], [P|Ps]) :-
    to_peano(N, P),
    to_peano_list(Ns, Ps).

:- check('occurs check is on', \+ (X = s(X))).

% upto/2
:- check('upto 0', upto(0, [])).
:- check('upto 3',
         (to_peano(3, N), to_peano_list([3,2,1], Ps), upto(N, Ps))).

% diag/3 and not_diag/3
:- check('diag forward',
         (to_peano(1, A), to_peano(2, B), to_peano(1, D), diag(A,B,D))).
:- check('diag backward',
         (to_peano(2, A), to_peano(1, B), to_peano(1, D), diag(A,B,D))).
:- check('not_diag accepts distance 2',
         (to_peano(1, A), to_peano(3, B), to_peano(1, D), not_diag(A,B,D))).
:- check('not_diag rejects diagonal',
         (to_peano(1, A), to_peano(2, B), to_peano(1, D), \+ not_diag(A,B,D))).

% no_attack/3
:- check('no_attack empty',
         (to_peano(1, Q), to_peano(1, D), no_attack([], Q, D))).
:- check('no_attack non-diagonal row',
         (to_peano(1, Q), to_peano(1, D), to_peano(3, R),
          no_attack([R], Q, D))).
:- check('no_attack rejects diagonal row',
         (to_peano(1, Q), to_peano(1, D), to_peano(2, R),
          \+ no_attack([R], Q, D))).

% safe/1
:- check('safe empty', safe([])).
:- check('safe known 4-queens layout',
         (to_peano_list([2,4,1,3], Q), safe(Q))).
:- check('safe rejects diagonal pair',
         (to_peano_list([1,2], Q), \+ safe(Q))).

% queens/2
:- check('queens 1 has one solution',
         (to_peano(1, N), findall(Q, queens(N,Q), Qs), Qs = [[s(0)]])).
:- check('queens 2 has no solution',
         (to_peano(2, N), \+ queens(N, _))).
:- check('queens 3 has no solution',
         (to_peano(3, N), \+ queens(N, _))).
:- check('queens 4 has two solutions',
         (to_peano(4, N), findall(Q, queens(N,Q), Qs), length(Qs, 2))).
:- check('queens 4 first solution is safe and a permutation',
         (to_peano(4, N), queens(N, Q), safe(Q),
          to_peano_list([1,2,3,4], Ns), permutation(Ns, Q))).
:- check('queens 8 has 92 solutions',
         (to_peano(8, N), findall(Q, queens(N,Q), Qs), length(Qs, 92))).
:- check('queens 8 includes known solution',
         (to_peano(8, N), to_peano_list([4,2,7,3,6,8,5,1], Q),
          queens(N, Q))).

% Library predicates used by the proof
:- check('nat 3', (to_peano(3,N), nat(N))).
:- check('plus 1+2=3',
         (to_peano(1,A), to_peano(2,B), to_peano(3,C), plus(A,B,C))).
:- check('permutation', permutation([a,b,c], [b,a,c])).

:- halt.
