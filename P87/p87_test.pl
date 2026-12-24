:- set_prolog_flag(occurs_check,true).
:- [p87].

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
lonely(graph([a,b,c], [e(b,c)])).

% Independent reference: connected(G,X,Y) iff there is a path X -> Y.
connected(G, X, Y) :-
    G = graph(Ns, _Es),
    member(Y, Ns),
    path_from(G, X, Y, [X]).

path_from(_G, X, X, _Seen).
path_from(G, X, Y, Seen) :-
    G = graph(_Ns, Es),
    ( member(e(X,Z), Es) ; member(e(Z,X), Es) ),
    \+ member(Z, Seen),
    path_from(G, Z, Y, [Z|Seen]).

reachable(G, X, Rs) :-
    findall(Y, connected(G, X, Y), Rs).

reach_ok(G, S) :-
    call(G, Graph),
    dfs(Graph, S, Seq),
    reachable(Graph, S, Rs),
    sort(Seq, SS),
    sort(Rs, RRS),
    SS = RRS,
    nodup(Seq),
    Seq = [S|_].

:- check('occurs check is on', \+ (X = f(X))).

% edge/3
:- check('edge a-b', edge([e(a,b)], a, b)).
:- check('edge b-a (undirected)', edge([e(a,b)], b, a)).
:- check('edge c-b (undirected)', edge([e(b,c),e(c,d)], c, b)).
:- check('not edge a-c', \+ edge([e(a,b),e(b,c)], a, c)).
:- check('not edge a-a (no self loop)', \+ edge([e(a,b)], a, a)).

% succ_list/4
:- check('succ_list of b in chain is [a,c]',
         (chain(G), G = graph(Ns,Es), succ_list(Ns, Es, b, Ys), Ys = [a,c])).
:- check('succ_list of a in chain is [b]',
         (chain(G), G = graph(Ns,Es), succ_list(Ns, Es, a, Ys), Ys = [b])).
:- check('succ_list of isolated node is []',
         (lonely(G), G = graph(Ns,Es), succ_list(Ns, Es, a, Ys), Ys = [])).
:- check('succ_list of unknown node is []',
         (chain(G), G = graph(Ns,Es), succ_list(Ns, Es, z, Ys), Ys = [])).

% dfs/3
:- check('dfs chain from a', (chain(G), dfs(G, a, [a,b,c,d]))).
:- check('dfs chain from c', (chain(G), dfs(G, c, [c,b,a,d]))).
:- check('dfs diamond from a', (diamond(G), dfs(G, a, [a,b,c,d]))).
:- check('dfs triangle from a', (triangle(G), dfs(G, a, [a,b,c]))).
:- check('dfs split from a is [a,b]', (split(G), dfs(G, a, [a,b]))).
:- check('dfs split from b is [b,a]', (split(G), dfs(G, b, [b,a]))).
:- check('dfs isolated node', (lonely(G), dfs(G, a, [a]))).
:- check('dfs needs a start node', (chain(G), \+ dfs(G, z, _))).
:- check('dfs is deterministic',
         (diamond(G), findall(S, dfs(G,a,S), Ss), Ss = [_])).

% Properties proved in p87.pr, checked at runtime:
% dfs:nodes -- every node of the sequence is a node of the graph.
:- check('dfs nodes are graph nodes (chain)',
         (chain(G), G = graph(Ns,_), dfs(G, a, Seq),
          \+ (member(X, Seq), \+ member(X, Ns)))).
:- check('dfs nodes are graph nodes (diamond)',
         (diamond(G), G = graph(Ns,_), dfs(G, a, Seq),
          \+ (member(X, Seq), \+ member(X, Ns)))).
% walk:nodes -- the same for the frontier traversal itself.
:- check('walk nodes are graph nodes',
         (diamond(G), G = graph(Ns,Es),
          walk(Ns, Es, [a], [], Seq),
          \+ (member(X, Seq), \+ member(X, Ns)))).
% succ_list:sound -- every successor is in the node list.
:- check('succ_list sound (diamond)',
         (diamond(G), G = graph(Ns,Es),
          succ_list(Ns, Es, b, Ys),
          \+ (member(Y, Ys), \+ member(Y, Ns)))).
% member:cons:2 -- member in a list implies member in a consed list.
:- check('member cons:2', (member(x, [y,x,z]), member(x, [w,y,x,z]))).

% Extra runtime checks (not proved): every reachable node is visited,
% no duplicates, the sequence starts with the start node.
:- check('reachable set, no dups, starts at start (chain a)', reach_ok(chain, a)).
:- check('reachable set, no dups, starts at start (chain c)', reach_ok(chain, c)).
:- check('reachable set, no dups, starts at start (diamond a)', reach_ok(diamond, a)).
:- check('reachable set, no dups, starts at start (triangle a)', reach_ok(triangle, a)).
:- check('reachable set, no dups, starts at start (split a)', reach_ok(split, a)).
:- check('reachable set, no dups, starts at start (split b)', reach_ok(split, b)).

:- halt.
