% P54: Check whether a given term represents a binary tree.
% A binary tree is either nil or t(Node, Left, Right), recursively.

% Specification predicate: btree/1.
btree(nil).
btree(t(_Node, L, R)) :- btree(L), btree(R).

% Recognizer required by the problem.
istree(nil).
istree(t(_Node, L, R)) :- istree(L), istree(R).
