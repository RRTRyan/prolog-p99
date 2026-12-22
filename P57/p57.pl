% P57: Binary search trees (dictionaries).
% Keys are Peano naturals ordered by the LPTP library @<.
% Trees use nil and t(Key, Left, Right). Duplicate keys are rejected.

% add(Key, Tree, NewTree): insert Key into BST Tree, preserving BST order.
add(X, nil, t(X, nil, nil)).
add(X, t(K, L, R), t(K, L1, R)) :- X @< K, add(X, L, L1).
add(X, t(K, L, R), t(K, L, R1)) :- K @< X, add(X, R, R1).

% construct(List, Tree): Tree is the BST obtained by inserting the list
% elements from left to right, starting from the empty tree.
construct(L, T) :- construct_acc(L, nil, T).

construct_acc([], T, T).
construct_acc([X|Xs], A, T) :- add(X, A, A1), construct_acc(Xs, A1, T).

% test_symmetric(List): construct the BST from List and test if symmetric.
test_symmetric(L) :- construct(L, T), symmetric(T).

% --- specification predicates ---

% bst(T): T is a binary search tree over Peano natural keys.
bst(nil).
bst(t(K, L, R)) :-
    nat(K),
    bst(L),
    bst(R),
    all_less(L, K),
    all_greater(R, K).

% all_less(T, K): every key in T is smaller than K.
all_less(nil, _K).
all_less(t(X, L, R), K) :- X @< K, all_less(L, K), all_less(R, K).

% all_greater(T, K): every key in T is greater than K.
all_greater(nil, _K).
all_greater(t(X, L, R), K) :- K @< X, all_greater(L, K), all_greater(R, K).

% all_nat(L): every element of L is a Peano natural.
all_nat([]).
all_nat([X|Xs]) :- nat(X), all_nat(Xs).
