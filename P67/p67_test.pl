:- set_prolog_flag(occurs_check,true).
:- [p67].

check(Name, Goal) :-
    (   call(Goal)
    ->  format("~w  OK~n", [Name])
    ;   format("~w  FAIL~n", [Name])
    ).

% The tree and the string of the problem statement
% (the string is a list of one-letter atoms; see p67.pl).
example_tree(t(a,
               t(b, t(d, nil, nil), t(e, nil, nil)),
               t(c, nil, t(f, t(g, nil, nil), nil)))).

example_chars([a,'(',b,'(',d,',',e,')',',',c,'(',',',f,'(',g,',',')',')',')']).

:- check('btree(nil)', btree(nil)).
:- check('btree leaf', btree(t(a,nil,nil))).
:- check('btree node', btree(t(a,t(b,nil,nil),nil))).
:- check('not btree arity 2', \+ btree(t(a,nil))).

:- check('dlist nil', tree_dlist(nil, [], [])).
:- check('dlist leaf', tree_dlist(t(a,nil,nil), [a], [])).
:- check('dlist leaf parenthesised', tree_dlist(t(a,nil,nil), [a,'(',',',')'], [])).
:- check('dlist prefix', tree_dlist(t(a,nil,nil), [a,x,y], [x,y])).
:- check('dlist two leaves',
          tree_dlist(t(a,t(b,nil,nil),t(c,nil,nil)), [a,'(',b,',',c,')'], [])).
:- check('dlist only left child',
          tree_dlist(t(a,t(b,nil,nil),nil), [a,'(',b,',',')'], [])).
:- check('dlist only right child',
          tree_dlist(t(a,nil,t(b,nil,nil)), [a,'(',',',b,')'], [])).

:- check('dlist parse example',
          ( example_chars(Cs), example_tree(T), tree_dlist(T, Cs, []) )).
:- check('dlist parse example builds expected tree',
          ( example_chars(Cs), example_tree(T),
            tree_dlist(P, Cs, []), P == T )).
:- check('dlist generate example',
          ( example_chars(Cs), example_tree(T),
            tree_dlist(T, Cs2, []), Cs2 == Cs )).
:- check('dlist roundtrip',
          ( example_chars(Cs),
            tree_dlist(T, Cs, []),
            tree_dlist(T, Cs2, []),
            Cs2 == Cs )).
:- check('dlist malformed no comma', \+ tree_dlist(_, [a,'(',b,')'], [])).
:- check('dlist malformed no close', \+ tree_dlist(_, [a,'(',b,',',c], [])).
:- check('dlist malformed tail', \+ tree_dlist(_, [a,'(',b,',',c,')'], [x])).

:- check('string nil', tree_string(nil, [])).
:- check('string leaf', tree_string(t(a,nil,nil), [a])).
:- check('string two leaves',
          tree_string(t(a,t(b,nil,nil),t(c,nil,nil)), [a,'(',b,',',c,')'])).
:- check('string only left child',
          tree_string(t(a,t(b,nil,nil),nil), [a,'(',b,',',')'])).
:- check('string only right child',
          tree_string(t(a,nil,t(b,nil,nil)), [a,'(',',',b,')'])).
:- check('string parse example',
          ( example_chars(Cs), example_tree(T), tree_string(P, Cs), P == T )).
:- check('string generate example',
          ( example_chars(Cs), example_tree(T),
            tree_string(T, Cs2), Cs2 == Cs )).
:- check('string roundtrip',
          ( example_chars(Cs),
            tree_string(T, Cs),
            tree_string(T, Cs2),
            Cs2 == Cs )).
:- check('string malformed', \+ tree_string(_, [a,'(',b,')'])).

% Properties proved in p67.pr: base-case parse determinacy and groundness.
:- check('dlist empty parse only nil',
          (findall(T, tree_dlist(T, [], []), Ts), Ts == [nil])).
:- check('dlist singleton parse only leaf',
          (findall(T, tree_dlist(T, [a], []), Ts), Ts == [t(a,nil,nil)])).
:- check('dlist ground tail gives ground string',
          (tree_dlist(t(a,t(b,nil,nil),nil), S, [x,y]), ground(S))).
:- check('string empty parse only nil',
          (findall(T, tree_string(T, []), Ts), Ts == [nil])).
:- check('string singleton parse only leaf',
          (findall(T, tree_string(T, [a]), Ts), Ts == [t(a,nil,nil)])).
:- check('string ground tree gives ground string',
          (tree_string(t(a,nil,t(b,nil,nil)), S), ground(S))).

% Properties proved in p67.pr: further parse determinacy and base roundtrips.
:- check('dlist nil:parse only nil-[]',
          (findall(T-R, tree_dlist(T, [], R), L), L == [nil-[]])).
:- check('dlist close:parse only nil',
          (findall(T, tree_dlist(T, [')'], [')']), Ts), Ts == [nil])).
:- check('dlist letter close parse only leaf',
          (findall(T, tree_dlist(T, [a,')'], [')']), Ts), Ts == [t(a,nil,nil)])).
:- check('nil roundtrip', tree_dlist(nil, [], [])).
:- check('nil roundtrip converse', \+ tree_dlist(t(a,nil,nil), [], [])).
:- check('leaf roundtrip', tree_dlist(t(a,nil,nil), [a], [])).
:- check('leaf roundtrip converse',
          (findall(T, tree_dlist(T, [a], []), Ts), Ts == [t(a,nil,nil)])).

% Documented limitation: the representation is not unique in general, so
% there is no global roundtrip theorem (two different trees share a string).
:- check('parse is not unique in general',
          (S = [a,'(',',',',',')'],
           tree_dlist(t(a,nil,t(',',nil,nil)), S, []),
           tree_dlist(t(a,t(',',nil,nil),nil), S, []))).
% On strings whose letters are distinct from the delimiters the parse is
% unique (checked empirically; not proved).
:- check('canonical example parses uniquely',
          (findall(T, tree_dlist(T, [a,'(',b,',',c,')'], []), Ts),
           Ts == [t(a,t(b,nil,nil),t(c,nil,nil))])).

:- halt.
