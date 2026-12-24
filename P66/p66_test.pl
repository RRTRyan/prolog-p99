:- set_prolog_flag(occurs_check,true).
:- [p66].

check(Name, Goal) :-
    ( call(Goal) -> format("~w  OK~n",[Name]) ; format("~w  FAIL~n",[Name]) ).

from_peano(0, 0).
from_peano(s(P), N) :- from_peano(P, M), N is M + 1.

plain(nil, nil).
plain(t(W,X,Y,L,R), t(W,XI,YI,PL,PR)) :-
    from_peano(X,XI), from_peano(Y,YI), plain(L,PL), plain(R,PR).

peano_list([], []).
peano_list([P|Ps], [N|Ns]) :- from_peano(P,N), peano_list(Ps,Ns).

:- check('nil', layout_binary_tree(nil,nil)).
:- check('leaf',
        ( layout_binary_tree(t(a,nil,nil), PT),
          plain(PT, t(a,1,1,nil,nil)) )).
:- check('balanced',
        ( layout_binary_tree(t(a,t(b,nil,nil),t(c,nil,nil)), PT),
          plain(PT, t(a,3,1,t(b,1,2,nil,nil),t(c,5,2,nil,nil))) )).
:- check('unbalanced',
        ( layout_binary_tree(t(a,t(b,t(d,nil,nil),nil),t(c,nil,nil)), PT),
          plain(PT, t(a,5,1,t(b,3,2,t(d,1,3,nil,nil),nil),
                         t(c,7,2,nil,nil))) )).

% btree / ptree specification predicates
:- check('btree nil', btree(nil)).
:- check('btree t', btree(t(a,t(b,nil,nil),nil))).
:- check('ptree',
        ( layout_binary_tree(t(a,t(b,nil,nil),t(c,nil,nil)), PT),
          ptree(PT) )).

% plus / pred
:- check('plus 1+1=2', plus(s(0),s(0),s(s(0)))).
:- check('plus 2+3=5', plus(s(s(0)),s(s(s(0))),s(s(s(s(s(0))))))).
:- check('plus fails', \+ plus(s(0),0,0)).
:- check('pred s(0)->0', pred(s(0),0)).
:- check('pred s(s(0))->s(0)', pred(s(s(0)),s(0))).
:- check('pred fails on 0', \+ pred(0,_)).

% tree_size
:- check('tree_size nil', tree_size(nil,0)).
:- check('tree_size leaf', tree_size(t(a,nil,nil),s(0))).
:- check('tree_size balanced',
        ( layout_binary_tree(t(a,t(b,nil,nil),t(c,nil,nil)), _),
          tree_size(t(a,t(b,nil,nil),t(c,nil,nil)), N),
          from_peano(N,3) )).

% inorder_x and columns
:- check('inorder_x balanced',
        ( layout_binary_tree(t(a,t(b,nil,nil),t(c,nil,nil)), PT),
          inorder_x(PT, Xs), peano_list(Xs,[1,3,5]) )).
:- check('columns 3 nodes from rank 1',
        ( columns(s(0), s(s(s(0))), Cs), peano_list(Cs,[1,3,5]) )).
:- check('columns 2 nodes from rank 2',
        ( columns(s(s(0)), s(s(0)), Cs), peano_list(Cs,[3,5]) )).

% rank invariant: layout(T, C0, Y, PT, C2) with C0 = 1 returns
% C2 = C0 + size(T), and the inorder columns are exactly 2*rank-1.
:- check('rank counter = C0 + size',
        ( T = t(a,t(b,nil,nil),t(c,nil,nil)),
          layout(T, s(0), s(0), _PT, End),
          tree_size(T, N), from_peano(N,3), from_peano(End,4) )).
:- check('inorder columns = 2*rank-1',
        ( T = t(a,t(b,nil,nil),t(c,nil,nil)),
          layout(T, s(0), s(0), PT, _End),
          tree_size(T, N),
          inorder_x(PT, Xs), columns(s(0), N, Cs), Xs = Cs )).

:- halt.
