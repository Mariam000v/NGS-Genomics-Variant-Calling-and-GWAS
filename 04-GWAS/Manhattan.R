# Q5. Plot the raw CMH p-values in marker order.
gwas <- read.table("HM_CMH.cmh", header = TRUE)
gwas <- gwas[order(gwas$CHR, gwas$BP), ]
gwas$logP <- -log10(gwas$P)
gwas$index <- seq_len(nrow(gwas))
centers <- tapply(gwas$index, gwas$CHR, mean)

png("Manhattan_plot.png", width = 3000, height = 1500, res = 250)
plot(gwas$index, gwas$logP,
     col = ifelse(gwas$CHR %% 2 == 0, "steelblue", "midnightblue"),
     pch = 20, cex = 0.5, xaxt = "n", xlab = "Chromosome",
     ylab = expression(-log[10](P)), ylim = c(0, 8),
     main = "Manhattan Plot - CMH Association Analysis")
axis(1, at = centers, labels = names(centers), cex.axis = 0.75)
abline(h = -log10(1e-06), col = "red", lty = 2, lwd = 2)
sig <- subset(gwas, P < 1e-06)
text(sig$index, sig$logP, labels = as.character(sig$SNP), pos = 3, cex = 0.8)
dev.off()
