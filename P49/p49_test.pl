:- set_prolog_flag(occurs_check,true).
:- [p49].

check(Name, Goal) :-
    (   call(Goal)
    ->  format("~w  OK~n", [Name])
    ;   format("~w  FAIL~n", [Name])
    ).

:- check('gray 0', (gray(0,C), C == [[]])).
:- check('gray 1',
         (gray(s(0),C), C == [[zero],[one]])).
:- check('gray 2',
         (gray(s(s(0)),C),
          C == [[zero,zero],[zero,one],[one,one],[one,zero]])).
:- check('gray 3',
         (gray(s(s(s(0))),C),
          C == [[zero,zero,zero],[zero,zero,one],[zero,one,one],
                [zero,one,zero],[one,one,zero],[one,one,one],
                [one,zero,one],[one,zero,zero]])).
:- check('gray 3 has 8 words',
         (gray(s(s(s(0))),C), length(C,8))).
:- check('gray 3 all words length 3',
         (gray(s(s(s(0))),C),
          forall(member(W,C), length(W,3)))).

:- halt.
