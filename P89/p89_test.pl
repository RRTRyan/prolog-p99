:- set_prolog_flag(occurs_check,true).
:- [p89].

check(Name, Goal) :-
    (   call(Goal)
    ->  format("~w  OK~n", [Name])
    ;   format("~w  FAIL~n", [Name])
    ).

% graphs used by the tests
empty(graph([], [])).
single(graph([a], [])).
path3(graph([a,b,c], [e(a,b), e(b,c)])).
square(graph([a,b,c,d], [e(a,b), e(b,c), e(c,d), e(d,a)])).
triangle(graph([a,b,c], [e(a,b), e(b,c), e(c,a)])).
k33(graph([a,b,c,d,e,f],
          [e(a,d),e(a,e),e(a,f),e(b,d),e(b,e),e(b,f),e(c,d),e(c,e),e(c,f)])).
loop(graph([a], [e(a,a)])).
split4(graph([a,b,c,d], [e(a,b), e(c,d)])).
odd5(graph([a,b,c,d,e], [e(a,b),e(b,c),e(c,d),e(d,e),e(e,a)])).
petersen(graph([a,b,c,d,e,f,g,h,i,j],
               [e(a,b),e(a,e),e(a,f),e(b,c),e(b,g),e(c,d),e(c,h),e(d,e),e(d,i),
                e(e,j),e(f,h),e(h,j),e(j,g),e(g,i),e(i,f)])).

answers(G, Ps) :- findall(A-B, bipartite(G, A, B), Ps).

% A and B partition Ns.
partition(Ns, A, B) :-
    msort(Ns, S),
    append(A, B, AB),
    msort(AB, S).

% Every edge of Es has one endpoint in A and the other in B.
crosses(_, _, []).
crosses(A, B, [e(X,Y)|Es]) :-
    (   ( member(X, A), member(Y, B) )
    ;   ( member(X, B), member(Y, A) ) ),
    crosses(A, B, Es).

:- check('occurs check is on', \+ (X = f(X))).

% bipartite/1
:- check('bipartite empty graph', (empty(G), bipartite(G))).
:- check('bipartite path', (path3(G), bipartite(G))).
:- check('bipartite square', (square(G), bipartite(G))).
:- check('bipartite K3,3', (k33(G), bipartite(G))).
:- check('not bipartite triangle', (triangle(G), \+ bipartite(G))).
:- check('not bipartite self loop', (loop(G), \+ bipartite(G))).
:- check('not bipartite 5-cycle', (odd5(G), \+ bipartite(G))).
:- check('not bipartite Petersen', (petersen(G), \+ bipartite(G))).
:- check('bipartite needs a graph term', \+ bipartite([a,b])).

% bipartite/3: the two parts are produced
:- check('empty graph has one split', (empty(G), answers(G, Ps), Ps = [[]-[]])).
:- check('single node has two splits',
         (single(G), answers(G, Ps), msort(Ps, [[]-[a], [a]-[]]))).
:- check('path has two splits', (path3(G), answers(G, Ps), length(Ps, 2))).
:- check('square has two splits', (square(G), answers(G, Ps), length(Ps, 2))).
:- check('K3,3 has two splits', (k33(G), answers(G, Ps), length(Ps, 2))).
:- check('two components have four splits',
         (split4(G), answers(G, Ps), length(Ps, 4))).
:- check('triangle has no split', (triangle(G), answers(G, Ps), Ps = [])).
:- check('every split partitions the nodes',
         (k33(G), G = graph(Ns,_), answers(G, Ps),
          \+ (member(A-B, Ps), \+ partition(Ns, A, B)))).
:- check('every split crosses every edge',
         (k33(G), G = graph(_,Es), answers(G, Ps),
          \+ (member(A-B, Ps), \+ crosses(A, B, Es)))).

% parts/3
:- check('parts empty', parts([], [], [])).
:- check('parts [a] in left part', parts([a], [a], [])).
:- check('parts [a] in right part', parts([a], [], [a])).
:- check('parts has 2^n answers',
         (findall(A-B, parts([a,b,c], A, B), Ps), length(Ps, 8))).

% crossing/3
:- check('crossing a-b', crossing([e(a,b)], [a], [b])).
:- check('crossing a-b reversed', crossing([e(a,b)], [b], [a])).
:- check('crossing empty edge list', crossing([], [a], [])).
:- check('crossing fails on same side', \+ crossing([e(a,b)], [a,b], [])).

% cross/4
:- check('cross a b', cross(a, b, [a], [b])).
:- check('cross b a', cross(a, b, [b], [a])).
:- check('cross fails on same side', \+ cross(a, b, [a], [a])).

% Properties proved in p89.pr, checked at runtime:
% cross:sound -- a crossing edge has its endpoints in opposite parts.
:- check('cross:sound',
         (member(A-B, [[a]-[b], [b]-[a], [a,b]-[], [x,y]-[z]]),
          \+ (cross(u, v, A, B),
              \+ ((member(u,A), member(v,B)) ; (member(u,B), member(v,A)))))).

% crossing:crosses -- every edge checked by crossing/3 crosses.
:- check('crossing:crosses',
         (member(ES-A-B, [[e(a,b),e(b,c)]-[a,c]-[b], [e(a,b)]-[b]-[a]]),
          crossing(ES, A, B),
          \+ (member(e(X,Y), ES), \+ cross(X, Y, A, B)))).

% parts:cover -- every node is in one of the two parts.
:- check('parts:cover',
         (findall(A-B, parts([a,b,c], A, B), Ps),
          \+ (member(A-B, Ps), member(X, [a,b,c]),
              \+ (member(X,A) ; member(X,B))))).

% parts:member:left / parts:member:right -- each part is a sublist of Ns.
:- check('parts:member:left',
         (findall(A-B, parts([a,b,c], A, B), Ps),
          \+ (member(A-B, Ps), member(X, A), \+ member(X, [a,b,c])))).
:- check('parts:member:right',
         (findall(A-B, parts([a,b,c], A, B), Ps),
          \+ (member(A-B, Ps), member(X, B), \+ member(X, [a,b,c])))).

% bipartite:cover -- every node of a bipartite graph is in a part.
:- check('bipartite:cover',
         (member(G, [graph([a,b,c],[e(a,b),e(b,c)]), graph([a,b],[e(a,b)])]),
          bipartite(G, A, B), G = graph(Ns,_),
          \+ (member(X, Ns), \+ (member(X,A) ; member(X,B))))).

% bipartite:crosses -- every edge of a bipartite graph crosses the parts.
:- check('bipartite:crosses',
         (member(G, [graph([a,b,c],[e(a,b),e(b,c),e(c,a)]),
                     graph([a,b,c],[e(a,b),e(b,c)])]),
          findall(A-B, bipartite(G,A,B), Ps), G = graph(_,ES),
          \+ (member(A-B, Ps), member(e(X,Y), ES),
              \+ ((member(X,A), member(Y,B)) ; (member(X,B), member(Y,A)))))).

:- halt.
