% P03: Find the K'th element of a list.
% The first element has index 1. Indices are Peano naturals:
%   1 = s(0), 2 = s(s(0)), 3 = s(s(s(0))), ...
element_at(X, [X|T], s(0)).
element_at(X, [Y|L], s(K)) :- element_at(X, L, K).
