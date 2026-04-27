function out = wiener_deblur(img, psf, snr)
H = psf2otf(psf, size(img));
out = real(ifft2((conj(H)./(abs(H).^2 + 1/snr)).*fft2(img)));
end
