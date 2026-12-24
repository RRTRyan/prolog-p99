:- set_prolog_flag(occurs_check,true).
:- [p65].

check(Name, Goal) :-
    ( call(Goal) -> format("~w  OK~n",[Name]) ; format("~w  FAIL~n",[Name]) ).

from_peano(0, 0).
from_peano(s(P), N) :- from_peano(P, M), N is M + 1.

plain(nil, nil).
plain(t(W,X,Y,L,R), t(W,XI,YI,PL,PR)) :-
    from_peano(X,XI), from_peano(Y,YI), plain(L,PL), plain(R,PR).

:- check('nil', layout_binary_tree(nil,nil)).
:- check('leaf',
        ( layout_binary_tree(t(a,nil,nil), PT),
          plain(PT, t(a,1,1,nil,nil)) )).
:- check('balanced',
        ( layout_binary_tree(t(a,t(b,nil,nil),t(c,nil,nil)), PT),
          plain(PT, t(a,2,1,t(b,1,2,nil,nil),t(c,3,2,nil,nil))) )).
:- check('unbalanced',
        ( layout_binary_tree(t(a,t(b,t(d,nil,nil),nil),t(c,nil,nil)), PT),
          plain(PT, t(a,4,1,t(b,2,2,t(d,1,3,nil,nil),nil),
                         t(c,6,2,nil,nil))) )).
:- check('right chain',
        ( layout_binary_tree(t(a,nil,t(b,nil,t(c,nil,nil))), PT),
          plain(PT, t(a,4,1,nil,t(b,6,2,nil,t(c,7,3,nil,nil)))) )).
% --- helpers: Peano arithmetic -------------------------------------------

:- check('half 0 = 0', ( half(0,H), H == 0 )).
:- check('half 1 = 0', ( half(s(0),H), H == 0 )).
:- check('half 2 = 1', ( half(s(s(0)),H), H == s(0) )).
:- check('half 4 = 2', ( half(s(s(s(s(0)))),H), H == s(s(0)) )).

:- check('leq 0 _', leq(0,s(s(0)))).
:- check('leq 2 2', leq(s(s(0)),s(s(0)))).
:- check('leq 2 1 fails', \+ leq(s(s(0)),s(0))).

:- check('max 1 2 = 2', ( max(s(0),s(s(0)),M), M == s(s(0)) )).
:- check('max 2 1 = 2', ( max(s(s(0)),s(0),M), M == s(s(0)) )).

:- check('minus 3 1 = 2',
        ( minus(s(s(s(0))),s(0),Z), Z == s(s(0)) )).

:- check('pow2 0 = 1', ( pow2(0,P), P == s(0) )).
:- check('pow2 1 = 2', ( pow2(s(0),P), P == s(s(0)) )).
:- check('pow2 2 = 4', ( pow2(s(s(0)),P), P == s(s(s(s(0)))) )).

:- check('height leaf = 1',
        ( height(t(a,nil,nil),H), H == s(0) )).
:- check('height balanced = 2',
        ( height(t(a,t(b,nil,nil),t(c,nil,nil)),H), H == s(s(0)) )).

% --- grid: children at X-D/2 and X+D/2, offset halved --------------------

:- check('grid balanced',
        ( layout_binary_tree(t(a,t(b,nil,nil),t(c,nil,nil)), PT),
          height(t(a,t(b,nil,nil),t(c,nil,nil)), s(H0)),
          pow2(H0, D0),
          grid(PT, s(0), D0, D0) )).
:- check('grid unbalanced',
        ( layout_binary_tree(t(a,t(b,t(d,nil,nil),nil),t(c,nil,nil)), PT),
          height(t(a,t(b,t(d,nil,nil),nil),t(c,nil,nil)), s(H0)),
          pow2(H0, D0),
          grid(PT, s(0), D0, D0) )).
:- check('grid right chain',
        ( layout_binary_tree(t(a,nil,t(b,nil,t(c,nil,nil))), PT),
          height(t(a,nil,t(b,nil,t(c,nil,nil))), s(H0)),
          pow2(H0, D0),
          grid(PT, s(0), D0, D0) )).
:- check('grid wrong column fails',
        \+ grid(t(a,s(0),s(0),nil,nil), s(0), s(s(0)), s(s(0)))).

:- halt.
