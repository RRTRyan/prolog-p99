:- set_prolog_flag(occurs_check,true).
:- ['../P19/p19'].   % plus/3, append/3
:- ['../P54/p54'].   % btree/1
:- ['../P55/p55'].   % tree_size/2, almost_equal/2
:- ['../P59/p59'].   % hbal_tree/2, tree_height/2, hbal/1
:- [p60].

to_peano(0, 0).
to_peano(N, s(P)) :- N > 0, M is N - 1, to_peano(M, P).

from_peano(0, 0).
from_peano(s(P), N) :- from_peano(P, M), N is M + 1.

check(Name, Goal) :-
    (   call(Goal)
    ->  format("~w  OK~n", [Name])
    ;   format("~w  FAIL~n", [Name])
    ).

:- check('min_nodes 0 = 0', min_nodes(0,0)).
:- check('min_nodes 1 = 1',
         (to_peano(1,H), min_nodes(H,N), from_peano(N,1))).
:- check('min_nodes 2 = 2',
         (to_peano(2,H), min_nodes(H,N), from_peano(N,2))).
:- check('min_nodes 3 = 4',
         (to_peano(3,H), min_nodes(H,N), from_peano(N,4))).
:- check('min_nodes 4 = 7',
         (to_peano(4,H), min_nodes(H,N), from_peano(N,7))).
:- check('min_nodes 5 = 12',
         (to_peano(5,H), min_nodes(H,N), from_peano(N,12))).
:- check('min_nodes 6 = 20',
         (to_peano(6,H), min_nodes(H,N), from_peano(N,20))).

:- check('height_upto 3 enumerates 0..3',
         (to_peano(3,N),
          findall(H, height_upto(N,H), Hs),
          maplist(from_peano, Hs, [0,1,2,3]))).
:- check('height_upto 0 = [0]',
         (findall(H, height_upto(0,H), Hs),
          maplist(from_peano, Hs, [0]))).

:- check('max_height 0 = 0',
         (to_peano(0,N), max_height(N,H), from_peano(H,0))).
:- check('max_height 1 = 1',
         (to_peano(1,N), max_height(N,H), from_peano(H,1))).
:- check('max_height 2 = 2',
         (to_peano(2,N), max_height(N,H), from_peano(H,2))).
:- check('max_height 3 = 2',
         (to_peano(3,N), max_height(N,H), from_peano(H,2))).
:- check('max_height 6 = 3',
         (to_peano(6,N), max_height(N,H), from_peano(H,3))).
:- check('max_height 11 = 4',
         (to_peano(11,N), max_height(N,H), from_peano(H,4))).
:- check('max_height 15 = 5',
         (to_peano(15,N), max_height(N,H), from_peano(H,5))).
:- check('max_height 15 unique',
         (to_peano(15,N),
          findall(H, max_height(N,H), Hs), Hs = [s(s(s(s(s(0)))))] )).
:- check('max_height 15 is not 4',
         (to_peano(15,N), to_peano(4,H), \+ max_height(N,H))).

:- check('hbal_tree_nodes 0 count 1',
         (to_peano(0,N), findall(T, hbal_tree_nodes(N,T), Ts),
          length(Ts,1), Ts == [nil])).
:- check('hbal_tree_nodes 1 count 1',
         (to_peano(1,N), findall(T, hbal_tree_nodes(N,T), Ts),
          length(Ts,1))).
:- check('hbal_tree_nodes 2 count 2',
         (to_peano(2,N), findall(T, hbal_tree_nodes(N,T), Ts),
          length(Ts,2))).
:- check('hbal_tree_nodes 3 count 1',
         (to_peano(3,N), findall(T, hbal_tree_nodes(N,T), Ts),
          length(Ts,1))).
:- check('hbal_tree_nodes 4 count 4',
         (to_peano(4,N), findall(T, hbal_tree_nodes(N,T), Ts),
          length(Ts,4))).
:- check('hbal_tree_nodes 5 count 6',
         (to_peano(5,N), findall(T, hbal_tree_nodes(N,T), Ts),
          length(Ts,6))).
:- check('hbal_tree_nodes 7 count 17',
         (to_peano(7,N), findall(T, hbal_tree_nodes(N,T), Ts),
          length(Ts,17))).
:- check('hbal_tree_nodes 15 count 1553',
         (to_peano(15,N), findall(T, hbal_tree_nodes(N,T), Ts),
          length(Ts,1553))).
:- check('hbal_tree_nodes outputs are btree, hbal and size N',
         forall(between(0,9,K),
                (to_peano(K,N), hbal_tree_nodes(N,T),
                 btree(T), hbal(T), tree_size(T,N)))).
:- check('hbal_tree_nodes 2 rejects nil',
         (to_peano(2,N), \+ hbal_tree_nodes(N,nil))).

:- halt.
