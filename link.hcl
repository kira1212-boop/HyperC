// HyperC Linker Configuration (.hcl)
// header theme.hch
// header utils.hch
boot boot.hc
link kernel.hc
link shell.hc
ld linker.ld
out0 = boot.hcp
out1 = kernel.hcp
out2 = shell.hcp
image os.img
