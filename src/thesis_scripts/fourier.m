stabilize_video('./videos/input/vm_vstup.mp4', './videos/output/vm_vystup.mp4')
out = wiener_deblur(img, fspecial('motion',15,0), 100);
[psnr_val, ssim_val] = evaluate_metrics(original, out);