:- set_prolog_flag(occurs_check,true).
:- [p63].

check(Name, Goal) :-
    ( call(Goal) -> format("~w  OK~n",[Name]) ; format("~w  FAIL~n",[Name]) ).

count(nil, 0).
count(t(_, L, R), N) :- count(L, NL), count(R, NR), N is NL + NR + 1.

to_peano(0, 0).
to_peano(N, s(P)) :- N > 0, M is N - 1, to_peano(M, P).

% Level-order sequence of the nodes (nils included).
bfs([], []).
bfs([nil|Ts], [nil|Xs]) :- bfs(Ts, Xs).
bfs([t(X,L,R)|Ts], [X|Xs]) :- append(Ts, [L,R], Ts1), bfs(Ts1, Xs).

levelorder(T, Seq) :- bfs([T], Seq).

has_prefix_xs(0, _).
has_prefix_xs(K, [x|Xs]) :- K > 0, K1 is K - 1, has_prefix_xs(K1, Xs).

:- check('0 nodes', complete_binary_tree(0, nil)).
:- check('1 node', complete_binary_tree(s(0), t(x,nil,nil))).
:- check('2 nodes', complete_binary_tree(s(s(0)), t(x,t(x,nil,nil),nil))).
:- check('3 nodes', complete_binary_tree(s(s(s(0))),
        t(x,t(x,nil,nil),t(x,nil,nil)))).
:- check('4 nodes', complete_binary_tree(s(s(s(s(0)))),
        t(x,t(x,t(x,nil,nil),nil),t(x,nil,nil)))).
:- check('counts 0..8',
    forall(between(0,8,K),
        ( to_peano(K,P),
          complete_binary_tree(P,T),
          count(T,C),
          C =:= K ))).
:- check('levelorder left-adjusted 0..8',
    forall(between(0,8,K),
        ( to_peano(K,P),
          complete_binary_tree(P,T),
          levelorder(T,Seq),
          has_prefix_xs(K,Seq) ))).
:- check('result is a btree 0..8',
    forall(between(0,8,K),
        ( to_peano(K,P),
          complete_binary_tree(P,T),
          btree(T) ))).
:- check('unique',
    ( complete_binary_tree(s(s(s(0))), T1),
      complete_binary_tree(s(s(s(0))), T2),
      T1 = T2 )).
:- check('too few nodes fails', \+ complete_binary_tree(s(0), nil)).
:- halt.
