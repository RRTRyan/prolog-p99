% P69: Dotstring representation of binary trees.
% Tree syntax:  T  ::= nil | t(Label, T, T)
% Dotstring:    DS ::= '.' | Label DS DS
% A dotstring is the preorder sequence of node labels in which a dot is
% inserted whenever an empty subtree (nil) is encountered.

% Specification predicate: binary trees.
btree(nil).
btree(t(_Node, L, R)) :- btree(L), btree(R).

% proper(T): every node label of T is a letter, i.e. never the dot that
% marks an empty subtree.  Under this assumption the dotstring grammar is
% unambiguous (otherwise a node labelled '.' cannot be told from nil).
proper(nil).
proper(t(X, L, R)) :- \+ X = '.', proper(L), proper(R).

% tree_dotstring(T, DS): DS is the dotstring of the binary tree T.
tree_dotstring(T, DS) :- tree_dotstring_dl(T, DS, []).

% Difference-list worker: DS is the dotstring of T followed by Rest.
tree_dotstring_dl(nil, ['.'|Rest], Rest).
tree_dotstring_dl(t(X, L, R), [X|T], T0) :-
    tree_dotstring_dl(L, T, T1),
    tree_dotstring_dl(R, T1, T0).
