% P27: Group the elements of a set into disjoint subsets.
% Group sizes are Peano naturals.

% a) group3(L,G1,G2,G3): groups of 2, 3 and 4 elements.
group3(L, G1, G2, G3) :-
    group(L, [s(s(0)), s(s(s(0))), s(s(s(s(0))))], [G1, G2, G3]).

% b) group(L,Ns,Gs): Gs is a list of disjoint groups with sizes Ns that
% together use all elements of L.
group([], [], []).
group(L, [N|Ns], [G|Gs]) :- comb(N, L, G, R), group(R, Ns, Gs).

% comb(K,L,C,R): C is a combination of K elements of L (in their order in L)
% and R holds the remaining elements.
comb(0, L, [], L).
comb(s(K), [X|L], [X|C], R) :- comb(K, L, C, R).
comb(s(K), [X|L], C, [X|R]) :- comb(s(K), L, C, R).

% Specification predicates.
% sizes(Gs,Ns): the I'th group of Gs has length the I'th element of Ns.
sizes([], []).
sizes([G|Gs], [N|Ns]) :- my_length(G, N), sizes(Gs, Ns).
% nsum(Ns,S): S is the sum of the naturals in Ns.
nsum([], 0).
nsum([N|Ns], S) :- nsum(Ns, S0), plus(N, S0, S).

% --- LPTP library predicate, repeated for testing (not in p27.gr) ---
plus(0, Y, Y).
plus(s(X), Y, s(Z)) :- plus(X, Y, Z).
