% P25: Generate a random permutation of the elements of a list.
% As in P23, the random numbers are an explicit input list Cs of naturals.
% Uses my_length/2 (P04) and rnd_select/4 (P23); load their files first.
rnd_permu(L, Cs, P) :- my_length(L, N), rnd_select(L, N, Cs, P).
