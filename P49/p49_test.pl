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

:- check('nodup accepts distinct list',
         (nodup([a,b,c]))).
:- check('nodup rejects duplicate',
         (\+ nodup([a,b,a]))).

:- check('diff1 base 0 to 1',
         (diff1([zero],[one]))).
:- check('diff1 recursive prefix',
         (diff1([zero,zero],[zero,one]))).
:- check('diff1 rejects two differences',
         (\+ diff1([zero,zero],[one,one]))).

:- check('all_adj empty', (all_adj([]))).
:- check('all_adj singleton', (all_adj([[zero]]))).
:- check('all_adj adjacent pair',
         (all_adj([[zero],[one]]))).
:- check('all_adj rejects equal pair',
         (\+ all_adj([[zero],[zero]]))).

:- check('adj_boundary empty first',
         (adj_boundary([], [[one]]))).
:- check('adj_boundary empty tail',
         (adj_boundary([[zero]], []))).
:- check('adj_boundary matching boundary',
         (adj_boundary([[zero]], [[zero,zero]]))).
:- check('adj_boundary rejects wrong boundary',
         (\+ adj_boundary([[zero]], [[one,zero]]))).

:- check('gray 3 nodup',
         (gray(s(s(s(0))),C), nodup(C))).
:- check('gray 3 all_adj',
         (gray(s(s(s(0))),C), all_adj(C))).
:- check('gray 4 nodup and all_adj',
         (gray(s(s(s(s(0)))),C), nodup(C), all_adj(C))).

:- halt.
