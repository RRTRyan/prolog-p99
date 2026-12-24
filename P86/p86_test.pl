:- set_prolog_flag(occurs_check,true).
:- [p86].

% ---------------------------------------------------------------
% Test driver
% ---------------------------------------------------------------

check(Name, Goal) :-
    copy_term(Goal, Fresh),
    (   call(Fresh)
    ->  format("~w  OK~n", [Name])
    ;   format("~w  FAIL~n", [Name])
    ).

% OK when Generator has at least one solution and Property holds for
% every solution (variables are shared between the two goals).
check_property(Name, Generator, Property) :-
    copy_term(Generator-Property, Gen-Prop),
    (   \+ \+ call(Gen),
        \+ ( call(Gen), \+ call(Prop) )
    ->  format("~w  OK~n", [Name])
    ;   format("~w  FAIL~n", [Name])
    ).

g1(graph([b,c,d,f,g,h,k],[e(b,c),e(b,f),e(c,f),e(f,k),e(g,h)])).
triangle(graph([a,b,c],[e(a,b),e(b,c),e(c,a)])).
square(graph([a,b,c,d],[e(a,b),e(b,c),e(c,d),e(d,a)])).
split(graph([a,b,c],[e(a,b)])).

% A colouring is proper when no two nodes of a class are adjacent.
class_independent(G, Cl) :-
    \+ ( member(X, Cl), member(Y, Cl), X \== Y, adjacent(G, X, Y) ).
proper_classes(G, Cs) :-
    \+ ( member(Cl, Cs), \+ class_independent(G, Cl) ).

% Every node of the graph is in exactly one class.
covers_nodes(G, Cs) :-
    G = graph(Ns, _),
    forall(member(X, Ns),
           ( findall(Cl, (member(Cl, Cs), member(X, Cl)), L), L = [_] )),
    forall((member(Cl, Cs), member(X, Cl)), member(X, Ns)).

% ---------------------------------------------------------------
% Checks
% ---------------------------------------------------------------

main :-
    g1(G1), triangle(T), square(SQ), split(SP),

    % member/2
    check('member: present', member(b, [a,b,c])),
    check('member: absent', \+ member(d, [a,b,c])),

    % node/2
    check('node: present', node(G1, f)),
    check('node: isolated node', node(G1, d)),
    check('node: absent', \+ node(G1, a)),

    % adjacent/3
    check('adjacent: forward', adjacent(G1, b, f)),
    check('adjacent: backward', adjacent(G1, f, b)),
    check('adjacent: absent', \+ adjacent(G1, b, g)),

    % incident/3
    check('incident: list', incident([e(a,b),e(b,c),e(c,a)], b,
                                     [e(a,b),e(b,c)])),
    check('incident: none', incident([e(a,b)], c, [])),

    % count/3
    check('count: empty', count([], s(0), s(0))),
    check('count: three', count([a,b,c], 0, s(s(s(0))))),
    check('count: accumulator', count([a,b], s(0), s(s(s(0))))),

    % degree/3
    check('degree: b = 2', degree(G1, b, s(s(0)))),
    check('degree: f = 3', degree(G1, f, s(s(s(0))))),
    check('degree: isolated d = 0', degree(G1, d, 0)),
    check('degree: non-node fails', \+ degree(G1, a, _)),
    check_property('degree:nat',
      degree(G1, _N, D),
      ( is_nat(D) )),

    % degree_list/3
    check('degree_list: g1',
      ( degree_list([b,d], [e(b,c)], L),
        L == [d(b,s(0)), d(d,0)] )),
    check('degree_list: empty', degree_list([], [], [])),

    % insert_pair/3
    check('insert_pair: empty', insert_pair(d(a,0), [], [d(a,0)])),
    check('insert_pair: front',
      insert_pair(d(a,s(s(0))), [d(b,0)], [d(a,s(s(0))), d(b,0)])),
    check('insert_pair: middle',
      insert_pair(d(a,s(0)), [d(b,s(s(0))), d(c,0)],
                  [d(b,s(s(0))), d(a,s(0)), d(c,0)])),

    % sort_desc/2
    check('sort_desc: sorted',
      ( sort_desc([d(a,s(0)), d(b,s(s(s(0)))), d(c,0)], S),
        S == [d(b,s(s(s(0)))), d(a,s(0)), d(c,0)] )),
    check('sort_desc: empty', sort_desc([], [])),

    % strip/2
    check('strip: nodes', strip([d(a,s(0)), d(b,0)], [a,b])),
    check('strip: empty', strip([], [])),

    % nodes_by_degree/2
    check('nodes_by_degree: g1',
      ( nodes_by_degree(G1, S), S == [f,b,c,g,h,k,d] )),
    check('nodes_by_degree: triangle',
      ( nodes_by_degree(T, ST), ST == [a,b,c] )),
    check_property('nodes_by_degree: decreasing',
      nodes_by_degree(G1, S),
      ( non_increasing_degrees(G1, S) )),

    % adjacent_in/3
    check('adjacent_in: first', adjacent_in(G1, b, [f])),
    check('adjacent_in: later', adjacent_in(G1, b, [d,f])),
    check('adjacent_in: none', \+ adjacent_in(G1, b, [d,g])),

    % independent/2
    check('independent: yes', independent(G1, [d,g])),
    check('independent: no', \+ independent(G1, [g,h])),
    check('independent: empty', independent(G1, [])),

    % proper/2
    check('proper: yes', proper(G1, [[d,g,f],[k,h,b],[c]])),
    check('proper: no', \+ proper(G1, [[g,h]])),
    check('proper: empty', proper(G1, [])),

    % place/4
    check('place: new class', ( place(G1, a, [], C), C == [[a]] )),
    check('place: first class', ( place(G1, d, [[g]], C), C == [[d,g]] )),
    check('place: skips class with neighbour',
      ( place(G1, h, [[g],[b]], C), C == [[g],[h,b]] )),
    check('place: opens third class',
      ( place(G1, g, [[h],[d]], C), C == [[h],[g,d]] )),

    % colour_nodes/4
    check('colour_nodes: empty',
      ( colour_nodes(G1, [], [[a]], C), C == [[a]] )),
    check('colour_nodes: two nodes',
      ( colour_nodes(G1, [g,h], [], C), C == [[g],[h]] )),

    % colouring/2
    check('colouring: g1 classes',
      ( colouring(G1, C1), C1 == [[d,g,f],[k,h,b],[c]] )),
    check('colouring: g1 is proper',
      ( colouring(G1, C1), proper_classes(G1, C1) )),
    check('colouring: g1 covers nodes',
      ( colouring(G1, C1), covers_nodes(G1, C1) )),
    check('colouring: triangle needs 3 colours',
      ( colouring(T, CT), length(CT, 3) )),
    check('colouring: square needs 2 colours',
      ( colouring(SQ, CSQ), length(CSQ, 2) )),
    check('colouring: split graph is proper',
      ( colouring(SP, CSP), proper_classes(SP, CSP) )),
    check_property('colouring:proper',
      colouring(G1, C),
      proper_classes(G1, C)),

    true.

is_nat(0).
is_nat(s(N)) :- is_nat(N).

non_increasing_degrees(_G, [_]).
non_increasing_degrees(G, [X,Y|L]) :-
    degree(G, X, DX),
    degree(G, Y, DY),
    DY @=< DX,
    non_increasing_degrees(G, [Y|L]).

:- main.
:- halt.
