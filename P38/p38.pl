% P38: Compare the two methods of calculating Euler's totient function
% (P34 totient_phi/2 and P37 totient_phi_2/2).
% phi_agree(N, Phi): both methods give the same value Phi for N.
phi_agree(N, Phi) :- totient_phi(N, Phi), totient_phi_2(N, Phi).
