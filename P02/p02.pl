% P02: Find the last but one element of a list.
my_last_but_one(X, [X, _Y]).
my_last_but_one(X, [_Y | L]) :- my_last_but_one(X, L).
