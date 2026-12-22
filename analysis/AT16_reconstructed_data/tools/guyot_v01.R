# guyot_v01.R: Guyot et al. 2012 algorithm transcribed from the published R code (tot.events not used), line for line identical to tools/GUYOT_v01.py.
hist_right <- function(x, breaks) {           # R hist(x, breaks)$counts (right-closed, include.lowest) without plotting
  c <- integer(length(breaks) - 1)
  for (v in x) { j <- findInterval(v, breaks, left.open = TRUE); if (j < 1) j <- 1; if (j > length(c)) j <- length(c); c[j] <- c[j] + 1L }
  c
}
guyot <- function(t, S, trisk, nrisk) {
  lower <- vapply(trisk, function(tr) sum(t < tr) + 1L, integer(1))
  upper <- c(lower[-1] - 1L, length(t))
  keep <- which(lower <= upper & lower <= length(t))
  trisk <- trisk[keep]; nrisk <- as.integer(nrisk[keep]); lower <- lower[keep]; upper <- upper[keep]
  nint <- length(nrisk); nt <- upper[nint]
  ncen <- integer(nint); nhat <- rep(nrisk[1] + 1, nt + 1); cen <- integer(nt); d <- integer(nt); KM <- rep(1, nt); last_i <- rep(1L, nint); last <- 1L
  rnd <- function(x) as.integer(round(x))
  if (nint > 1) for (i in 1:(nint - 1)) {
    ncen[i] <- rnd(nrisk[i] * S[lower[i + 1]] / S[lower[i]] - nrisk[i + 1]); it <- 0
    while ((nhat[lower[i + 1]] > nrisk[i + 1]) || ((nhat[lower[i + 1]] < nrisk[i + 1]) && (ncen[i] > 0))) {
      it <- it + 1; if (it > 10000) stop("Guyot: no convergence")
      if (ncen[i] <= 0) { cen[lower[i]:upper[i]] <- 0L; ncen[i] <- 0L }
      if (ncen[i] > 0) {
        ct <- t[lower[i]] + (1:ncen[i]) * (t[lower[i + 1]] - t[lower[i]]) / (ncen[i] + 1)
        cen[lower[i]:upper[i]] <- hist_right(ct, t[lower[i]:lower[i + 1]])
      }
      nhat[lower[i]] <- nrisk[i]; last <- last_i[i]
      for (k in lower[i]:upper[i]) {
        if (i == 1 && k == lower[i]) { d[k] <- 0L; KM[k] <- 1 } else { d[k] <- rnd(nhat[k] * (1 - S[k] / KM[last])); KM[k] <- KM[last] * (1 - d[k] / nhat[k]) }
        nhat[k + 1] <- nhat[k] - d[k] - cen[k]
        if (d[k] != 0) last <- k
      }
      ncen[i] <- as.integer(ncen[i] + (nhat[lower[i + 1]] - nrisk[i + 1]))
    }
    if (nhat[lower[i + 1]] < nrisk[i + 1]) nrisk[i + 1] <- as.integer(nhat[lower[i + 1]])
    last_i[i + 1] <- last
  }
  n <- nint
  ncen[n] <- if (nint > 1) as.integer(min(rnd(sum(ncen[1:(n - 1)]) * (t[upper[n]] - t[lower[n]]) / (t[upper[n - 1]] - t[lower[1]])), nrisk[n])) else 0L
  if (ncen[n] <= 0) { if (upper[n] > lower[n]) cen[lower[n]:(upper[n] - 1)] <- 0L; ncen[n] <- 0L }
  if (ncen[n] > 0) {
    ct <- t[lower[n]] + (1:ncen[n]) * (t[upper[n]] - t[lower[n]]) / (ncen[n] + 1)
    cen[lower[n]:(upper[n] - 1)] <- hist_right(ct, t[lower[n]:upper[n]])
  }
  nhat[lower[n]] <- nrisk[n]; last <- last_i[n]
  for (k in lower[n]:upper[n]) {
    d[k] <- if (KM[last] != 0) rnd(nhat[k] * (1 - S[k] / KM[last])) else 0L
    KM[k] <- if (nhat[k] > 0) KM[last] * (1 - d[k] / nhat[k]) else KM[last]
    nhat[k + 1] <- nhat[k] - d[k] - cen[k]
    if (nhat[k + 1] < 0) { nhat[k + 1] <- 0; cen[k] <- as.integer(nhat[k] - d[k]) }
    if (d[k] != 0) last <- k
  }
  N0 <- nrisk[1]; time <- rep(t[nt], N0); ev <- integer(N0); kk <- 1L
  for (j in 1:nt) if (d[j] > 0) { time[kk:(kk + d[j] - 1)] <- t[j]; ev[kk:(kk + d[j] - 1)] <- 1L; kk <- kk + d[j] }
  if (nt > 1) for (j in 1:(nt - 1)) if (cen[j] > 0) { time[kk:(kk + cen[j] - 1)] <- (t[j] + t[j + 1]) / 2; ev[kk:(kk + cen[j] - 1)] <- 0L; kk <- kk + cen[j] }
  data.frame(time = time[1:N0], event = ev[1:N0])
}
