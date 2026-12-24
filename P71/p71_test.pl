:- set_prolog_flag(occurs_check,true).
:- [p71].

% check(Name, Goal): Goal must succeed.
check(Name, Goal) :-
    (   call(Goal)
    ->  format("~w  OK~n", [Name])
    ;   format("~w  FAIL~n", [Name])
    ).

% check_fail(Name, Goal): Goal must fail.
check_fail(Name, Goal) :-
    (   call(Goal)
    ->  format("~w  FAIL~n", [Name])
    ;   format("~w  OK~n", [Name])
    ).

% Peano <-> integer conversion helpers.
to_peano(0, 0) :- !.
to_peano(N, s(P)) :- N > 0, M is N - 1, to_peano(M, P).

from_peano(0, 0) :- !.
from_peano(s(P), N) :- from_peano(P, M), N is M + 1.

ipl_int(Tree, N) :- ipl(Tree, P), from_peano(P, N).

% The example tree of P70.
example_tree(T) :-
    T = t(a,[t(f,[t(g,[])]),t(c,[]),t(b,[t(d,[]),t(e,[])])]).

% ---------------------------------------------------------------------
% ipl/2 -- representative cases
% ---------------------------------------------------------------------
:- check('ipl(t(a,[]), 0)', (ipl(t(a,[]), I), I == 0)).
:- check('ipl(t(a,[t(b,[])]), 1)', (ipl(t(a,[t(b,[])]), I), I == s(0))).
:- check('ipl(t(a,[t(b,[]),t(c,[])]), 2)',
         (ipl(t(a,[t(b,[]),t(c,[])]), I), I == s(s(0)))).
:- check('ipl chain a-b-c = 3', (T = t(a,[t(b,[t(c,[])])]), ipl_int(T, N), N =:= 3)).
:- check('ipl chain a-b-c-d = 6',
         (T = t(a,[t(b,[t(c,[t(d,[])])])]), ipl_int(T, N), N =:= 6)).
:- check('ipl example tree of P70 = 9', (example_tree(T), ipl_int(T, N), N =:= 9)).
:- check('ipl of a star t(r,[t(a,[]),t(b,[]),t(c,[])]) = 3',
         (T = t(r,[t(a,[]),t(b,[]),t(c,[])]), ipl_int(T, N), N =:= 3)).

% ---------------------------------------------------------------------
% ipl_f/4 -- the accumulator helper
% ---------------------------------------------------------------------
:- check('ipl_f([], D, A, A)', (ipl_f([], s(0), s(0), I), I == s(0))).
:- check('ipl_f([t(a,[])], 0, 0, 0)', (ipl_f([t(a,[])], 0, 0, I), I == 0)).
:- check('ipl_f([t(a,[])], s(0), 0, s(0))',
         (ipl_f([t(a,[])], s(0), 0, I), I == s(0))).
:- check('ipl_f([t(a,[t(b,[])])], s(0), s(0), s(s(s(s(0)))))',
         (ipl_f([t(a,[t(b,[])])], s(0), s(0), I), I == s(s(s(s(0)))))).

% ---------------------------------------------------------------------
% plus/3 -- library predicate repeated in p71.pl
% ---------------------------------------------------------------------
:- check('plus(0, s(0), s(0))', (plus(0, s(0), R), R == s(0))).
:- check('plus(s(0), s(0), s(s(0)))', (plus(s(0), s(0), R), R == s(s(0)))).
:- check('plus(2, 3, 5)', (to_peano(2, A), to_peano(3, B), plus(A, B, C),
         from_peano(C, N), N =:= 5)).
:- check_fail('not plus(s(0), 0, 0)', plus(s(0), 0, 0)).

% ---------------------------------------------------------------------
% istree/1 and forest/1
% ---------------------------------------------------------------------
:- check('istree(t(a,[]))', istree(t(a,[]))).
:- check('istree(example)', (example_tree(T), istree(T))).
:- check('forest([])', forest([])).
:- check('forest([t(a,[]),t(b,[t(c,[])])])', forest([t(a,[]),t(b,[t(c,[])])])).
:- check_fail('not istree(t(a,b))', istree(t(a,b))).
:- check_fail('not istree(foo)', istree(foo)).
:- check_fail('not forest([a])', forest([a])).

% ---------------------------------------------------------------------
% Properties proved in p71.pr, checked at runtime
% ---------------------------------------------------------------------
% ipl_f:types / ipl:types: the result is a Peano natural.
:- check('ipl:types',
         (example_tree(T), ipl(T, I), nonvar(I), (I = 0 ; I = s(_)))).
% ipl_f:uniqueness / ipl:uniqueness: the result is unique.
:- check('ipl:uniqueness', (example_tree(T), ipl(T, I1), ipl(T, I2), I1 == I2)).
:- check('ipl_f:uniqueness',
         (ipl_f([t(a,[t(b,[])]),t(c,[])], s(0), 0, I1),
          ipl_f([t(a,[t(b,[])]),t(c,[])], s(0), 0, I2), I1 == I2)).
% ipl_f:existence / ipl:existence: a result exists for a well-formed tree.
:- check('ipl:existence', (example_tree(T), ipl(T, I), nonvar(I))).
% ipl_f:termination / ipl:termination: the (+,-) call pattern terminates.
:- check('ipl:termination on ground tree', (example_tree(T), istree(T), ipl(T, _))).

:- halt.
