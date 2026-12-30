% P02: Find the last but one element of a list.
last_but_one(X, [X, Y]).
last_but_one(X, [Y | T]) :- last_but_one(X, T).
