:- set_prolog_flag(occurs_check,true).
:- ['../P19/p19'].   % plus/3, nat/1 for standalone testing
:- [p55].

to_peano(0, 0).
to_peano(N, s(P)) :- N > 0, M is N - 1, to_peano(M, P).

% Decode a generated tree: replace node labels with x.
xtree(nil, nil).
xtree(t(_,L,R), t(x,L1,R1)) :- xtree(L,L1), xtree(R,R1).

check(Name, Goal) :-
    (   call(Goal)
    ->  format("~w  OK~n", [Name])
    ;   format("~w  FAIL~n", [Name])
    ).

check_count(N, Want) :-
    to_peano(N, P),
    findall(T, cbal_tree(P, T), Ts),
    length(Ts, Len),
    (   Len =:= Want
    ->  format("cbal_tree(~w) count ~w  OK~n", [N, Len])
    ;   format("cbal_tree(~w) count ~w (want ~w)  FAIL~n", [N, Len, Want])
    ).

:- check('cbal_tree(0, nil)', cbal_tree(0, nil)).
:- check('cbal_tree(1) single leaf',
         (to_peano(1, P), findall(T, cbal_tree(P, T), [T]), T == t(x,nil,nil))).
:- check('cbal_tree(2) two shapes',
         (to_peano(2, P), findall(T, cbal_tree(P, T), Ts), length(Ts, 2))).
:- check_count(0, 1).
:- check_count(1, 1).
:- check_count(2, 2).
:- check_count(3, 1).
:- check_count(4, 4).
:- check_count(5, 4).
:- check_count(6, 4).
:- check_count(7, 1).

:- check('P55 example member for N=4',
         (to_peano(4, P),
          cbal_tree(P, T),
          T == t(x, t(x,nil,nil), t(x, nil, t(x,nil,nil))))).
:- check('all generated trees satisfy cbal spec',
         forall((between(0,7,N), to_peano(N,P), cbal_tree(P,T)), cbal(T))).
:- check('all generated trees have right tree_size',
         forall((between(0,7,N), to_peano(N,P), cbal_tree(P,T)),
                (tree_size(T, S), S == P))).
:- check('tree_size rejects non-tree', \+ tree_size(t(x,nil), 0)).
:- check('cbal rejects unbalanced',
         \+ cbal(t(x, t(x, t(x,nil,nil), nil), nil))).

:- halt.
