:- set_prolog_flag(occurs_check,true).
:- [p68].

check(Name, Goal) :-
    ( call(Goal) -> format("~w  OK~n",[Name]) ; format("~w  FAIL~n",[Name]) ).

% The example tree of P67: a(b(d,e),c(,f(g,))).
example(t(a, t(b, t(d,nil,nil), t(e,nil,nil)),
          t(c, nil, t(f, t(g,nil,nil), nil)))).

:- check('preorder: empty tree', preorder(nil, [])).
:- check('inorder: empty tree', inorder(nil, [])).
:- check('preorder: leaf', preorder(t(a,nil,nil), [a])).
:- check('inorder: leaf', inorder(t(a,nil,nil), [a])).
:- check('preorder: example tree (abdecfg)',
    ( example(T), preorder(T, [a,b,d,e,c,f,g]) )).
:- check('inorder: example tree',
    ( example(T), inorder(T, [d,b,e,a,c,g,f]) )).
:- check('preorder: left chain', preorder(t(a,t(b,t(c,nil,nil),nil),nil),
    [a,b,c])).
:- check('inorder: left chain', inorder(t(a,t(b,t(c,nil,nil),nil),nil),
    [c,b,a])).
:- check('pre_in_tree: empty', pre_in_tree([], [], nil)).
:- check('pre_in_tree: leaf', pre_in_tree([a], [a], t(a,nil,nil))).
:- check('pre_in_tree: left chain',
    pre_in_tree([a,b], [b,a], t(a, t(b,nil,nil), nil))).
:- check('pre_in_tree: right chain',
    pre_in_tree([a,b], [a,b], t(a, nil, t(b,nil,nil)))).
:- check('pre_in_tree: example tree',
    ( example(T),
      preorder(T, P), inorder(T, I),
      pre_in_tree(P, I, T2), T2 = T )).
:- check('pre_in_tree: inconsistent sequences fail',
    \+ pre_in_tree([a,b], [a], _)).
:- check('pre_in_tree: empty preorder, nonempty inorder fails',
    \+ pre_in_tree([], [a], _)).
:- check('pre_in_tree: repeated labels give several trees',
    ( setof(T, pre_in_tree([a,b,a], [b,a,a], T), Ts),
      Ts = [_,_|_] )).
:- check('left_inorder: splits around the root',
    ( left_inorder([b,a,c], a, L, R), L = [b], R = [c] )).
:- check('left_inorder: root first',
    ( left_inorder([a,b], a, L, R), L = [], R = [b] )).
:- check('split_pre_in: remainder is threaded',
    ( split_pre_in([a,b], [a], T, R), T = t(a,nil,nil), R = [b] )).
:- check('split_pre_in: full parse leaves no remainder',
    ( split_pre_in([a,b,c], [b,a,c], T, R), R = [],
      T = t(a, t(b,nil,nil), t(c,nil,nil)) )).
:- check('preorder: non-tree fails', \+ preorder(foo, _)).
:- check('inorder: non-tree fails', \+ inorder(foo, _)).
:- halt.
