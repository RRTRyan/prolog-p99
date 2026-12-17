% P06: Find out whether a list is a palindrome.
% Uses my_reverse/2 from P05 (load ../P05/p05.pl first).
palindrome(L) :- my_reverse(L, L).
