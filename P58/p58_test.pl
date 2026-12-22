:- set_prolog_flag(occurs_check,true).
:- ['../P19/p19'].   % plus/3, append/3, nat/1
:- ['../P55/p55'].   % almost_equal/2, cbal_tree/2
:- ['../P56/p56'].   % symmetric/1
:- [p58].

to_peano(0, 0).
to_peano(N, s(P)) :- N > 0, M is N - 1, to_peano(M, P).

check(Name, Goal) :-
    (   call(Goal)
    ->  format("~w  OK~n", [Name])
    ;   format("~w  FAIL~n", [Name])
    ).

:- check('sym_cbal_trees(0, [nil])',
         (to_peano(0,P), sym_cbal_trees(P, Ts), Ts == [nil])).
:- check('sym_cbal_trees(1) single leaf',
         (to_peano(1,P), sym_cbal_trees(P, Ts),
          Ts == [t(x,nil,nil)])).
:- check('sym_cbal_trees(2) none',
         (to_peano(2,P), sym_cbal_trees(P, Ts), Ts == [])).
:- check('sym_cbal_trees(3) one',
         (to_peano(3,P), sym_cbal_trees(P, Ts),
          Ts == [t(x,t(x,nil,nil),t(x,nil,nil))])).
:- check('sym_cbal_trees(4) none',
         (to_peano(4,P), sym_cbal_trees(P, Ts), Ts == [])).
:- check('sym_cbal_trees(5) two exact',
         (to_peano(5,P), sym_cbal_trees(P, Ts),
          A = t(x,nil,t(x,nil,nil)),
          B = t(x,t(x,nil,nil),nil),
          Ts == [t(x,A,B), t(x,B,A)])).
:- check('sym_cbal_trees(6) none',
         (to_peano(6,P), sym_cbal_trees(P, Ts), Ts == [])).
:- check('sym_cbal_trees(7) one',
         (to_peano(7,P), sym_cbal_trees(P, Ts), length(Ts, 1))).

:- check('counts 0..15 (odd only)',
         (to_peano(15,_P15), findall(N-C,
             (between(0,15,N), to_peano(N,PN), sym_cbal_trees(PN,Ts),
              length(Ts,C)), Pairs),
          Pairs == [0-1,1-1,2-0,3-1,4-0,5-2,6-0,7-1,
                    8-0,9-4,10-0,11-4,12-0,13-4,14-0,15-1])).

:- check('sym_cbal_trees(57) count 256',
         (to_peano(57,P), sym_cbal_trees(P, Ts), length(Ts, 256))).

:- check('all outputs are symmetric cbal trees, 0..9',
         forall(between(0,9,N),
                (to_peano(N,P), sym_cbal_trees(P,Ts),
                 forall(member(T,Ts),
                        (cbal_tree(P,T), symmetric(T)))))).

:- check('complete: every symmetric cbal tree appears, 0..9',
         forall(between(0,9,N),
                (to_peano(N,P), sym_cbal_trees(P,Ts),
                 forall((cbal_tree(P,T), symmetric(T)),
                        member(T,Ts))))).

:- check('no duplicate outputs, 0..9',
         forall(between(0,9,N),
                (to_peano(N,P), sym_cbal_trees(P,Ts),
                 sort(Ts, Sorted), length(Ts,L), length(Sorted,L)))).

:- check('even positive N has no symmetric tree, 2..20',
         forall((between(2,20,N), N mod 2 =:= 0),
                (to_peano(N,P), sym_cbal_trees(P,Ts), Ts == []))).

:- halt.
