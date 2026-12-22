:- set_prolog_flag(occurs_check,true).
:- ['../P19/p19'].   % plus/3, append/3
:- ['../P54/p54'].   % btree/1
:- ['../P55/p55'].   % almost_equal/2
:- [p59].

to_peano(0, 0).
to_peano(N, s(P)) :- N > 0, M is N - 1, to_peano(M, P).

from_peano(0, 0).
from_peano(s(P), N) :- from_peano(P, M), N is M + 1.

check(Name, Goal) :-
    (   call(Goal)
    ->  format("~w  OK~n", [Name])
    ;   format("~w  FAIL~n", [Name])
    ).

:- check('hbal_tree 0 = [nil]',
         (to_peano(0,H), findall(T, hbal_tree(H,T), Ts),
          Ts == [nil])).
:- check('hbal_tree 1 count 1',
         (to_peano(1,H), findall(T, hbal_tree(H,T), Ts),
          length(Ts,1), Ts == [t(x,nil,nil)])).
:- check('hbal_tree 2 count 3',
         (to_peano(2,H), findall(T, hbal_tree(H,T), Ts), length(Ts,3))).
:- check('hbal_tree 3 count 15',
         (to_peano(3,H), findall(T, hbal_tree(H,T), Ts), length(Ts,15))).
:- check('hbal_tree 3 contains example',
         (to_peano(3,H),
          Example = t(x,
                      t(x,t(x,nil,nil),t(x,nil,nil)),
                      t(x,t(x,nil,nil),t(x,nil,nil))),
          hbal_tree(H,Example))).
:- check('hbal_tree 4 count 315',
         (to_peano(4,H), findall(T, hbal_tree(H,T), Ts), length(Ts,315))).
:- check('hbal_tree 5 count 108675',
         (to_peano(5,H), findall(T, hbal_tree(H,T), Ts),
          length(Ts,108675))).

:- check('max_nat 0 0 0', max_nat(0,0,0)).
:- check('max_nat 0 2 2',
         (to_peano(2,N), max_nat(0,N,N))).
:- check('max_nat 3 1 3',
         (to_peano(3,A), to_peano(1,B), max_nat(A,B,A))).
:- check('max_nat 1 3 3',
         (to_peano(1,A), to_peano(3,B), max_nat(A,B,B))).
:- check('max_nat uniqueness 2 5',
         (to_peano(2,A), to_peano(5,B),
          findall(M, max_nat(A,B,M), Ms), Ms == [s(s(s(s(s(0)))))] )).

:- check('tree_height nil 0', tree_height(nil,0)).
:- check('tree_height leaf 1',
         (to_peano(1,H), tree_height(t(x,nil,nil),H))).
:- check('tree_height example 3',
         (to_peano(3,H),
          Example = t(x,
                      t(x,t(x,nil,nil),t(x,nil,nil)),
                      t(x,t(x,nil,nil),t(x,nil,nil))),
          tree_height(Example,H))).
:- check('hbal example',
         (Example = t(x,
                      t(x,t(x,nil,nil),t(x,nil,nil)),
                      t(x,t(x,nil,nil),t(x,nil,nil))),
          hbal(Example))).
:- check('not hbal unbalanced',
         (Bad = t(x, t(x,t(x,nil,nil),t(x,nil,nil)), nil),
          \+ hbal(Bad))).
:- check('hbal_tree outputs height 0..3',
         forall(between(0,3,N),
                (to_peano(N,H), hbal_tree(H,T),
                 tree_height(T,H2), from_peano(H2,NH), NH =:= N,
                 hbal(T), btree(T)))).
:- check('all hbal_tree 3 outputs are height balanced',
         forall((to_peano(3,H), hbal_tree(H,T)),
                (hbal(T), tree_height(T,H)))).

:- halt.
