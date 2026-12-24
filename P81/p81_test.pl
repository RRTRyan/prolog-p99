:- set_prolog_flag(occurs_check,true).
:- [p81].

check(Name, Goal) :-
    (   call(Goal)
    ->  format("~w  OK~n", [Name])
    ;   format("~w  FAIL~n", [Name])
    ).

nodup(L) :-
    sort(L, S),
    length(L, N),
    length(S, N).

chain(graph([a,b,c,d], [e(a,b),e(b,c),e(c,d)])).
diamond(graph([a,b,c,d], [e(a,b),e(b,c),e(b,d),e(c,d)])).
triangle(graph([a,b,c], [e(a,b),e(b,c),e(c,a)])).
split(graph([a,b,c,d], [e(a,b),e(c,d)])).

:- check('occurs check is on', \+ (X = f(X))).

% node/2
:- check('node a', (chain(G), node(G, a))).
:- check('node d', (chain(G), node(G, d))).
:- check('not node z', (chain(G), \+ node(G, z))).

% adjacent/3
:- check('adjacent a b', (chain(G), adjacent(G, a, b))).
:- check('adjacent b a (undirected)', (chain(G), adjacent(G, b, a))).
:- check('adjacent c b (undirected)', (chain(G), adjacent(G, c, b))).
:- check('not adjacent a c', (chain(G), \+ adjacent(G, a, c))).
:- check('not adjacent a a (no self loop)', (chain(G), \+ adjacent(G, a, a))).

% path/4
:- check('path a->a is [a]', (chain(G), findall(P, path(G,a,a,P), Ps), Ps = [[a]])).
:- check('path a->c', (chain(G), findall(P, path(G,a,c,P), Ps), Ps = [[a,b,c]])).
:- check('path a->d', (chain(G), findall(P, path(G,a,d,P), Ps), Ps = [[a,b,c,d]])).
:- check('no path a->d when disconnected',
         (split(G), findall(P, path(G,a,d,P), Ps), Ps = [])).
:- check('path b->b when isolated', (split(G), findall(P, path(G,b,b,P), Ps), Ps = [[b]])).
:- check('two paths in diamond',
         (diamond(G), findall(P, path(G,a,d,P), Ps), msort(Ps, [[a,b,c,d],[a,b,d]]))).
:- check('two paths in triangle a->c',
         (triangle(G), findall(P, path(G,a,c,P), Ps), msort(Ps, [[a,b,c],[a,c]]))).
:- check('paths in triangle are acyclic',
         (triangle(G), findall(P, path(G,a,c,P), Ps),
          \+ (member(P, Ps), \+ nodup(P)))).
:- check('path needs a node as start',
         (chain(G), \+ path(G, z, c, _))).
:- check('path needs a node as end',
         (chain(G), \+ path(G, a, z, _))).
:- check('given path accepted', (chain(G), path(G, a, c, [a,b,c]))).
:- check('wrong path rejected', (chain(G), \+ path(G, a, c, [a,c]))).

% walk/6
:- check('walk first node',
         (chain(G), walk(G, a, d, P, [], [a]), P = [a|_])).
:- check('walk open tail closes at target',
         (chain(G), walk(G, a, c, P, R, [a]), R = [], P = [a,b,c])).

% Properties proved in p81.pr, checked at runtime:
% path:nodes -- every node of a path is a node of the graph.
:- check('path nodes are graph nodes',
         (diamond(G), G = graph(Ns,_),
          findall(P, path(G,a,d,P), Ps),
          \+ (member(P, Ps), member(X, P), \+ member(X, Ns)))).
% path:first -- every path starts at A.
:- check('path starts at A',
         (diamond(G), findall(P, path(G,a,d,P), Ps),
          \+ (member(P, Ps), P = [X|_], X \= a))).
% adjacent:sound -- an adjacent pair is an edge or a reversed edge.
:- check('adjacent is an edge',
         (diamond(G), G = graph(_, Es), adjacent(G, b, d),
          (member(e(b,d), Es) ; member(e(d,b), Es)))).
% node:member -- a node is listed in the node list.
:- check('node is listed',
         (diamond(G), G = graph(Ns,_), node(G, c), member(c, Ns))).
% member:singleton -- a singleton list contains its element.
:- check('member singleton', member(k, [k])).

:- halt.
