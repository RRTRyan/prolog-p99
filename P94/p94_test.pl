:- set_prolog_flag(occurs_check,true).
:- [p94].

check(Name, Goal) :-
    (   call(Goal)
    ->  format("~w  OK~n", [Name])
    ;   format("~w  FAIL~n", [Name])
    ).

to_peano(0, 0).
to_peano(N, s(P)) :-
    N > 0,
    N1 is N - 1,
    to_peano(N1, P).

peano_nodes([], []).
peano_nodes([N|Ns], [P|Ps]) :-
    to_peano(N, P),
    peano_nodes(Ns, Ps).

:- check('occurs check is on', \+ (X = s(X))).

% Ranges and candidate edges
:- check('upto 3',
         (to_peano(3,N), peano_nodes([3,2,1],Ns), upto(N,Ns))).
:- check('pair_with',
         (to_peano(3,U), peano_nodes([2,1],Vs),
          pair_with(U,Vs,[e(U,s(s(0))),e(U,s(0))]))).
:- check('pairs for three nodes',
         (peano_nodes([3,2,1],Ns),
          to_peano(3,A), to_peano(2,B), to_peano(1,C),
          pairs(Ns,[e(A,B),e(A,C),e(B,C)]))).

% Subsets
:- check('subset empty', subset([], [])).
:- check('subset enumerates four subsets of two items',
         (findall(S, subset([a,b],S), Ss), length(Ss,4))).
:- check('subset keeps selected element',
         subset([a,b], [a])).

% Incidence, edge lists and degrees
:- check('incident first endpoint', incident(s(s(0)), s(s(0)), s(0))).
:- check('incident second endpoint', incident(s(0), s(s(0)), s(0))).
:- check('incident rejects other node',
         \+ incident(s(0), s(s(0)), s(s(s(0))))).
:- check('edge_list', edge_list([e(s(0),0), e(s(s(0)),s(0))])).
:- check('degree two',
         (to_peano(3,N), to_peano(2,D),
          degree(N,[e(s(s(s(0))),s(s(0))),e(s(s(s(0))),s(0))],D))).
:- check('degree zero',
         (to_peano(9,N), degree(N,[e(s(0),0)],0))).

% Regularity
:- check('K3 is 2-regular',
         (to_peano(3,N), to_peano(2,K),
          to_peano(3,A), to_peano(2,B), to_peano(1,C),
          regular(N,K,[e(A,B),e(A,C),e(B,C)]))).
:- check('path is not 2-regular',
         (to_peano(3,N), to_peano(2,K),
          to_peano(3,A), to_peano(2,B), to_peano(1,C),
          \+ regular(N,K,[e(A,B),e(B,C)]))).

% Generator counts (labeled graphs)
:- check('0-regular graph on 6 nodes',
         (to_peano(6,N), to_peano(0,K),
          findall(G, k_regular(N,K,G), Gs), length(Gs,1))).
:- check('2-regular graphs on 3 nodes: one labeled triangle',
         (to_peano(3,N), to_peano(2,K),
          findall(G, k_regular(N,K,G), Gs), length(Gs,1))).
:- check('2-regular graphs on 4 nodes: three labeled cycles',
         (to_peano(4,N), to_peano(2,K),
          findall(G, k_regular(N,K,G), Gs), length(Gs,3))).
:- check('3-regular graphs on 4 nodes: one K4',
         (to_peano(4,N), to_peano(3,K),
          findall(G, k_regular(N,K,G), Gs), length(Gs,1))).
:- check('3-regular graphs on 6 nodes: seventy labeled graphs',
         (to_peano(6,N), to_peano(3,K),
          findall(G, k_regular(N,K,G), Gs), length(Gs,70))).
:- check('impossible degree fails',
         (to_peano(3,N), to_peano(3,K), \+ k_regular(N,K,_))).
:- check('generated 6-node graph is regular',
         (to_peano(6,N), to_peano(3,K),
          k_regular(N,K,graph(N,Es)), regular(N,K,Es), edge_list(Es))).

:- halt.
