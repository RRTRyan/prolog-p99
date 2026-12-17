% P33: Two numbers are coprime when their greatest common divisor is 1.
% gcd/3 is the library predicate (P32); load ../P32/p32.pl first.
coprime(X, Y) :- gcd(X, Y, s(0)).
