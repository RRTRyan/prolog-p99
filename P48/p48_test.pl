:- set_prolog_flag(occurs_check,true).
:- ['../P46/p46'].
:- ['../P47/p47'].
:- [p48].

check(Name, Goal) :-
    (   call(Goal)
    ->  format("~w  OK~n", [Name])
    ;   format("~w  FAIL~n", [Name])
    ).

:- check('assign []', assign([])).
:- check('assign one', assign([true])).
:- check('assign two', assign([true,fail])).
:- check('assign two rows', (findall([A,B], assign([A,B]), Rs),
                              length(Rs,4))).
:- check('table 3 vars 8 rows',
         (findall([A,B,C,T],
                  table([A,B,C], A and (B or C) equ A and B or A and C, T),
                  Rows),
          length(Rows,8))).
:- check('table tautology all true',
         (findall(T,
                  table([A,B,C], A and (B or C) equ A and B or A and C, T),
                  Ts),
          Ts == [true,true,true,true,true,true,true,true])).
:- check('table one variable',
         (findall([A,T], table([A], or(A, not A), T), Rows),
          Rows == [[true,true],[fail,true]])).
:- check('table 2 vars row',
         table([true,fail], and(var(true), or(var(true), var(fail))), true)).
:- halt.
