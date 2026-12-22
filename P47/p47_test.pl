:- set_prolog_flag(occurs_check,true).
:- ['../P46/p46'].
:- [p47].

check(Name, Goal) :-
    (   call(Goal)
    ->  format("~w  OK~n", [Name])
    ;   format("~w  FAIL~n", [Name])
    ).

:- check('not fail', not(fail)).
:- check('not true fails', \+ not(true)).
:- check('not var true fails', \+ not(var(true))).
:- check('and operator', and(true, true)).
:- check('or operator', or(fail, true)).
:- check('impl operator', impl(fail, fail)).
:- check('equ operator', equ(true, true)).
:- check('precedence not > and',
         expr(not(fail) and true, true)).
:- check('parse A and B as and(A,B)',
         (T = (true and true), T == and(true,true))).
:- check('parse A or B as or(A,B)',
         (T = (true or fail), T == or(true,fail))).
:- check('parse not B as not(B)',
         (T = (not true), T == not(true))).
:- check('parse A and B or C',
         (T = (true and fail or true), T == or(and(true,fail),true))).
:- check('table with operators has 4 rows',
         (findall([A,B,T], table(A,B, A and (A or not B), T), Rows),
          length(Rows,4))).
:- check('table operators row tt',
         table(true,true, true and (true or not true), true)).
:- check('table operators row tf',
         table(true,fail, true and (true or not fail), true)).
:- check('table operators row ft',
         table(fail,true, fail and (fail or not true), fail)).
:- check('table operators row ff',
         table(fail,fail, fail and (fail or not fail), fail)).

:- halt.
