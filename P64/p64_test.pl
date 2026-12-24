:- set_prolog_flag(occurs_check,true).
:- [p64].

check(Name, Goal) :-
    ( call(Goal) -> format("~w  OK~n",[Name]) ; format("~w  FAIL~n",[Name]) ).

from_peano(0, 0).
from_peano(s(P), N) :- from_peano(P, M), N is M + 1.

plain(nil, nil).
plain(t(W,X,Y,L,R), t(W,XI,YI,PL,PR)) :-
    from_peano(X,XI), from_peano(Y,YI), plain(L,PL), plain(R,PR).

% Representative trees, reused by the specification tests.
tree(t(a,nil,nil)).
tree(t(a,t(b,nil,nil),nil)).
tree(t(a,t(b,nil,nil),t(c,nil,nil))).
tree(t(a,t(b,t(d,nil,nil),nil),t(c,nil,nil))).

:- check('nil', layout_binary_tree(nil,nil)).
:- check('leaf', ( layout_binary_tree(t(a,nil,nil), PT),
                   PT = t(a,s(0),s(0),nil,nil) )).
:- check('left child',
        ( layout_binary_tree(t(a,t(b,nil,nil),nil), PT),
          plain(PT,t(a,2,1,t(b,1,2,nil,nil),nil)) )).
:- check('right child',
        ( layout_binary_tree(t(a,nil,t(c,nil,nil)), PT),
          plain(PT,t(a,1,1,nil,t(c,2,2,nil,nil))) )).
:- check('balanced',
        ( layout_binary_tree(t(a,t(b,nil,nil),t(c,nil,nil)), PT),
          plain(PT,t(a,2,1,t(b,1,2,nil,nil),t(c,3,2,nil,nil))) )).
:- check('deep left',
        ( layout_binary_tree(t(a,t(b,t(d,nil,nil),nil),t(c,nil,nil)), PT),
          plain(PT,t(a,3,1,t(b,2,2,t(d,1,3,nil,nil),nil),
                      t(c,4,2,nil,nil))) )).
:- check('inverse',
        ( layout_binary_tree(T,
            t(a,s(s(0)),s(0),t(b,s(0),s(s(0)),nil,nil),
                               t(c,s(s(s(0))),s(s(0)),nil,nil))),
          T = t(a,t(b,nil,nil),t(c,nil,nil)) )).

% --- specification predicates ---

:- check('inorder_positions: empty', inorder_positions(nil, [])).
:- check('inorder_positions: balanced',
        ( layout_binary_tree(t(a,t(b,nil,nil),t(c,nil,nil)), PT),
          inorder_positions(PT, [s(0),s(s(0)),s(s(s(0)))]) )).
:- check('inorder_positions: left chain',
        ( layout_binary_tree(t(a,t(b,t(d,nil,nil),nil),nil), PT),
          inorder_positions(PT, [s(0),s(s(0)),s(s(s(0)))]) )).

:- check('count: empty', count(s(0), [], s(0))).
:- check('count: successive',
        count(s(0), [s(0),s(s(0)),s(s(s(0)))], s(s(s(s(0))))) ).
:- check('count: wrong list fails', \+ count(s(0), [s(s(0))], _)).
:- check('count: wrong start fails', \+ count(s(s(0)), [s(0)], _)).

:- check('depths: empty', depths(nil, s(0), [])).
:- check('depths: balanced',
        ( depths(t(a,t(b,nil,nil),t(c,nil,nil)), s(0),
                  [s(s(0)),s(0),s(s(0))]) )).
:- check('depths: deep left',
        ( depths(t(a,t(b,t(d,nil,nil),nil),t(c,nil,nil)), s(0),
                  [s(s(s(0))),s(s(0)),s(0),s(s(0))]) )).
:- check('depths_pt: balanced',
        ( layout_binary_tree(t(a,t(b,nil,nil),t(c,nil,nil)), PT),
          depths_pt(PT, [s(s(0)),s(0),s(s(0))]) )).

% Proved properties (p64.pr), checked at run time on every sample tree:
% layout:positions and layout:depths say that the inorder sequence of X
% values is the successive list starting at the initial counter, and that
% the Y values are exactly the depths.
:- check('spec: positions are successive',
        forall(( tree(T), layout_binary_tree(T,PT) ),
               ( inorder_positions(PT,Q), count(s(0), Q, _) ))).
:- check('spec: depths are the depths',
        forall(( tree(T), layout_binary_tree(T,PT) ),
               ( depths_pt(PT,D), depths(T, s(0), D) ))).

:- halt.
