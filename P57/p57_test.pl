:- set_prolog_flag(occurs_check,true).
:- ['../P19/p19'].   % nat/1, plus/3
:- ['../P56/p56'].   % symmetric/1, mirror/2
:- [p57].

to_peano(0, 0).
to_peano(N, s(P)) :- N > 0, M is N - 1, to_peano(M, P).

to_plist([], []).
to_plist([X|Xs], [P|Ps]) :- to_peano(X, P), to_plist(Xs, Ps).

check(Name, Goal) :-
    (   call(Goal)
    ->  format("~w  OK~n", [Name])
    ;   format("~w  FAIL~n", [Name])
    ).

:- check('add into empty tree', add(s(0), nil, t(s(0), nil, nil))).

:- check('add smaller key left',
         (to_peano(3, P3), to_peano(2, P2),
          add(P2, t(P3,nil,nil), T),
          T == t(P3, t(P2,nil,nil), nil))).

:- check('add larger key right',
         (to_peano(3, P3), to_peano(5, P5),
          add(P5, t(P3,nil,nil), T),
          T == t(P3, nil, t(P5,nil,nil)))).

:- check('add duplicate fails', (to_peano(3, P3), \+ add(P3, t(P3,nil,nil), _))).

:- check('construct example',
         (to_plist([3,2,5,7,1], L),
          construct(L, T),
          to_plist([3,2,5,7,1], L2),
          L2 = [P3,P2,P5,P7,P1],
          T == t(P3, t(P2, t(P1,nil,nil), nil),
                   t(P5, nil, t(P7,nil,nil))))).

:- check('construct empty list', construct([], nil)).

:- check('construct gives bst',
         forall((member(L0, [[3,2,5,7,1], [5,3,18,1,4,12,21], [3,2,5,7,4], []]),
                 to_plist(L0, L), construct(L, T)),
                bst(T))).

:- check('test_symmetric yes example',
         (to_plist([5,3,18,1,4,12,21], L), test_symmetric(L))).

:- check('test_symmetric no example',
         (to_plist([3,2,5,7,4], L), \+ test_symmetric(L))).

:- check('test_symmetric singleton', (to_peano(1,P), test_symmetric([P]))).
:- check('test_symmetric empty', test_symmetric([])).

:- check('bst rejects unordered tree',
         (to_peano(3,P3), to_peano(5,P5),
          \+ bst(t(P3, t(P5,nil,nil), nil)) )).
:- check('bst accepts ordered tree',
         (to_peano(3,P3), to_peano(2,P2), to_peano(5,P5),
          bst(t(P3, t(P2,nil,nil), t(P5,nil,nil))))).
:- check('bst rejects wrong order',
         (to_peano(3,P3), to_peano(5,P5),
          \+ bst(t(P3, t(P5,nil,nil), nil)))).
:- check('all_less checks all keys',
         (to_peano(4,P4), to_peano(5,P5), to_peano(6,P6), to_peano(7,P7),
          all_less(t(P5, t(P4,nil,nil), t(P6,nil,nil)), P7),
          \+ all_less(t(P5, t(P4,nil,nil), t(P6,nil,nil)), P6))).

:- halt.
