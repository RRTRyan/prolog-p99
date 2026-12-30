% P06: Find out whether a list is a palindrome.
% my_reverse/2 is the P05 predicate, included here for standalone testing.
% In the LPTP proof it is imported from P05 via needs_gr/needs_thm.
my_reverse([], []).
my_reverse([X|L], R) :- my_reverse(L, R1), append(R1, [X], R).

palindrome(L) :- my_reverse(L, L).
