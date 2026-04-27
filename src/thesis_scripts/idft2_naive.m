function f = idft2_naive(F)
[M, N] = size(F);
f = zeros(M, N);
for x = 1:M
    for y = 1:N
        sum_val = 0;
        for u = 1:M
            for v = 1:N
                sum_val = sum_val + F(u, v) * exp(1i*2*pi*((u-1)*(x-1)/M + (v-1)*(y-1)/N));
            end
        end
        f(x, y) = real(sum_val)/(M*N);
    end
end
end
