% P04: Find the number of elements of a list.
% The result is a Peano natural: 0, s(0), s(s(0)), ...
my_length([], 0).
my_length([_X|L], s(N)) :- my_length(L, N).
