% P58: Generate-and-test paradigm.
% Construct all symmetric, completely balanced binary trees with a given
% number of nodes. Node labels are x.
% Depends on P55 (almost_equal/2), P56 (symmetric/1), and library append/3
% (provided by P19 in standalone tests).

% sym_cbal_trees(N, Ts): Ts is the list of all symmetric completely
% balanced binary trees with N nodes, in generator order.
sym_cbal_trees(N, Ts) :-
    all_cbal_trees(N, Cs),
    filter_symmetric(Cs, Ts).

% all_cbal_trees(N, Ts): Ts is the list of all completely balanced binary
% trees with N nodes (the same solution set as P55 cbal_tree/2).
all_cbal_trees(0, [nil]).
all_cbal_trees(s(N), Ts) :-
    sum_pairs(N, Pairs),
    balanced_pairs(Pairs, BPs),
    trees_for_pairs(BPs, Ts).

% sum_pairs(N, Ps): Ps lists every p(L,R) with plus(L,R,N), in plus/3 order.
sum_pairs(0, [p(0,0)]).
sum_pairs(s(N), [p(0,s(N))|Rest]) :-
    sum_pairs(N, Pairs),
    shift_pairs(Pairs, Rest).

shift_pairs([], []).
shift_pairs([p(L,R)|Ps], [p(s(L),R)|Rest]) :-
    shift_pairs(Ps, Rest).

% balanced_pairs(Ps, BPs): keep only pairs satisfying almost_equal/2.
balanced_pairs([], []).
balanced_pairs([p(L,R)|Ps], [p(L,R)|Rest]) :-
    almost_equal(L, R),
    balanced_pairs(Ps, Rest).
balanced_pairs([p(L,R)|Ps], Rest) :-
    \+ almost_equal(L, R),
    balanced_pairs(Ps, Rest).

% trees_for_pairs(Ps, Ts): build all combinations t(x,L,R) for each pair
% p(L,R) in Ps, concatenating in pair order.
trees_for_pairs([], []).
trees_for_pairs([p(L,R)|Ps], Ts) :-
    all_cbal_trees(L, Ls),
    all_cbal_trees(R, Rs),
    combine(Ls, Rs, Here),
    trees_for_pairs(Ps, Rest),
    append(Here, Rest, Ts).

% combine(Ls, Rs, Ts): Cartesian product t(x,L,R) over L in Ls, R in Rs.
combine([], _, []).
combine([L|Ls], Rs, Ts) :-
    pair_with(L, Rs, Here),
    combine(Ls, Rs, Rest),
    append(Here, Rest, Ts).

pair_with(_, [], []).
pair_with(L, [R|Rs], [t(x,L,R)|Ts]) :-
    pair_with(L, Rs, Ts).

% filter_symmetric(Cs, Ts): keep only symmetric trees from Cs.
filter_symmetric([], []).
filter_symmetric([T|Ts], [T|Rest]) :-
    symmetric(T),
    filter_symmetric(Ts, Rest).
filter_symmetric([T|Ts], Rest) :-
    \+ symmetric(T),
    filter_symmetric(Ts, Rest).
