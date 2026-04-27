function F = dft2_naive(f)
[M, N] = size(f);
F = zeros(M, N);
for u = 1:M
    for v = 1:N
        sum_val = 0;
        for x = 1:M
            for y = 1:N
                sum_val = sum_val + f(x, y) * exp(-1i*2*pi*((u-1)*(x-1)/M + (v-1)*(y-1)/N));
            end
        end
        F(u, v) = sum_val;
    end
end
end
