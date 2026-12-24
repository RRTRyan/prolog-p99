:- set_prolog_flag(occurs_check,true).
:- [p82].

% ---------------------------------------------------------------
% Test driver
% ---------------------------------------------------------------

check(Name, Goal) :-
    (   call(Goal)
    ->  format("~w  OK~n", [Name])
    ;   format("~w  FAIL~n", [Name])
    ).

% OK when Generator has at least one solution and Property holds for
% every solution (variables are shared between the two goals).
check_property(Name, Generator, Property) :-
    (   \+ \+ call(Generator),
        \+ ( call(Generator), \+ call(Property) )
    ->  format("~w  OK~n", [Name])
    ;   format("~w  FAIL~n", [Name])
    ).

g1(graph([a,b,c,d], [e(a,b), e(b,c), e(c,a), e(c,d)])).
g_tree(graph([a,b,c], [e(a,b), e(b,c)])).
g_dig(digraph([a,b,c], [a(a,b), a(b,c), a(c,a)])).
g_dag(digraph([a,b,c], [a(a,b), a(b,c)])).
g_loop(graph([a], [e(a,a)])).

% ---------------------------------------------------------------
% Checks
% ---------------------------------------------------------------

main :-
    g1(G1), g_tree(GT), g_dig(DG), g_dag(DA), g_loop(GL),

    % member/2
    check('member: present', member(b, [a,b,c])),
    check('member: absent', \+ member(d, [a,b,c])),
    check('member: binds', (member(MX, [a]) -> MX == a ; fail)),

    % delete/3
    check('delete: middle', delete(b, [a,b,c], [a,c])),
    check('delete: first occurrence only',
      delete(a, [a,b,a], [b,a])),
    check('delete: absent fails', \+ delete(d, [a,b,c], _)),

    % nodes/2
    check('nodes: graph', nodes(G1, [a,b,c,d])),
    check('nodes: digraph', nodes(DG, [a,b,c])),

    % adjacent/3
    check('adjacent: graph forward', adjacent(G1, a, b)),
    check('adjacent: graph backward', adjacent(G1, b, a)),
    check('adjacent: graph absent', \+ adjacent(G1, a, d)),
    check('adjacent: digraph forward', adjacent(DG, a, b)),
    check('adjacent: digraph no reverse', \+ adjacent(DG, b, a)),

    % path/5
    check('path: exact solutions',
      ( findall(PP, path(G1, b, a, [a,c,d], PP), PPs),
        msort(PPs, PS), PS == [[b,a],[b,c,a]] )),
    check('path: target unreachable', \+ path(G1, a, d, [d], _)),
    check_property('path:list', path(G1, b, a, [a,c,d], PL), is_list(PL)),
    check_property('path:last', path(G1, b, a, [a,c,d], PLa), last(PLa, a)),
    check_property('path:walk', path(G1, b, a, [a,c,d], PW),
      walk(G1, b, a, PW)),
    check_property('path:member',
      path(G1, b, a, [a,c,d], PM),
      (\+
        ( member(WM, PM), \+ ( WM == b ; member(WM, [a,c,d]) ) ))),

    % walk/4
    check('walk: yes', walk(G1, a, a, [a,b,c,a])),
    check('walk: bad edge', \+ walk(G1, a, a, [a,b,d,a])),
    check('walk: from b', walk(G1, b, a, [b,c,a])),
    check('walk: single node', walk(G1, a, a, [a])),

    % last/2
    check('last: hit', last([a,b,c], c)),
    check('last: miss', \+ last([a,b,c], b)),
    check('last: empty', \+ last([], _)),
    check('last: singleton', last([a], a)),

    % closed/1
    check('closed: triangle', closed([a,b,a])),
    check('closed: self loop', closed([a,a])),
    check('closed: open fails', \+ closed([a,b])),
    check('closed: single node fails', \+ closed([a])),

    % cycle/3
    check('cycle: all cycles at a',
      ( findall(CP, cycle(G1, a, CP), CPs),
        sort(CPs, CS),
        CS == [[a,b,a],[a,b,c,a],[a,c,a],[a,c,b,a]] )),
    check('cycle: undirected tree only 2-cycles',
      ( findall(TP, cycle(GT, a, TP), TPs), sort(TPs, TS),
        TS == [[a,b,a]] )),
    check('cycle: digraph cycle',
      ( findall(DP, cycle(DG, a, DP), DPs), sort(DPs, DS),
        DS == [[a,b,c,a]] )),
    check('cycle: dag has none', \+ cycle(DA, a, _)),
    check('cycle: self loop',
      ( findall(LP, cycle(GL, a, LP), LPs), sort(LPs, LS),
        LS == [[a,a]] )),
    check('cycle: unknown node fails', \+ cycle(GT, z, _)),
    check_property('cycle:list', cycle(G1, a, CL), is_list(CL)),
    check_property('cycle:closed', cycle(G1, a, CC), closed(CC)),
    check_property('cycle:walk', cycle(G1, a, CW), walk(G1, a, a, CW)),
    check_property('cycle:member', cycle(G1, a, CM),
      (\+
        ( member(NM, CM), \+ ( NM == a ; member(NM, [a,b,c,d]) ) ))),

    true.

:- main.
:- halt.
