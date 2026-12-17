% P03: Find the K'th element of a list (the first element is number 1).
% K is a Peano natural: 0, s(0), s(s(0)), ...
element_at(X, [X|_L], s(0)).
element_at(X, [_Y|L], s(K)) :- element_at(X, L, K).
