% P56: Symmetric binary trees.
% mirror(T1,T2): T2 has the mirrored structure of T1 (node labels ignored).
% symmetric(T): T is structurally symmetric.

btree(nil).
btree(t(_Node, L, R)) :- btree(L), btree(R).

% Structural equality: same shape, ignoring node labels.
same_shape(nil, nil).
same_shape(t(_N1, L1, R1), t(_N2, L2, R2)) :-
    same_shape(L1, L2),
    same_shape(R1, R2).

mirror(nil, nil).
mirror(t(_N1, L, R), t(_N2, RL, LR)) :-
    mirror(L, LR),
    mirror(R, RL).

symmetric(nil).
symmetric(t(_Node, L, R)) :- mirror(L, R).
