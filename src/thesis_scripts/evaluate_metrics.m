function [psnr_val, ssim_val] = evaluate_metrics(original, processed)
psnr_val = psnr(processed, original);
ssim_val = ssim(processed, original);
end
