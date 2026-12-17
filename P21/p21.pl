% P21: Insert an element at a given position into a list (counting from 1).
% K is a Peano natural. Uses remove_at/4 from P20 (load ../P20/p20.pl first):
% inserting X at K into L gives R exactly when removing the K'th element
% of R gives X and L.
insert_at(X, L, K, R) :- remove_at(X, R, K, L).
