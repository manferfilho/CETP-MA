# HOUSE_FUNCTIONS_v02.R  |  CETP-MA  |  shared functions, sourced by the steps that draw figures
# ---------------------------------------------------------------------------------------------
# Sourced with the repository root found, not typed:
#   source(file.path(root, "analysis", "common", "HOUSE_FUNCTIONS_v02.R"), encoding = "UTF-8")
# Contents:
#   1  constants (PROJECT_DIR and directories; the aesthetic constants of the figures)
#   2  file_hash()                     sha256 of a file (digest)
#   3  export_all()                    TIFF 1200 dpi, PNG 300 dpi and vector PDF of one drawing function, with a manifest line for each file
#   4  guard (a)  count_guard(), read_sheet()   expected k / N / events with stopifnot semantics
#   5  guard (b)  geometry registry (g_text, g_mtext, g_segments, g_rect, geom_record), check_geometry(),
#                 png_border_guard(), export_with_guards()
#   6  guard (c)  assert_repro(), repro_table()  stop and report, never adjust
#   7  write_session_info(analysis)    SESSION_INFO_<analysis>.txt in ANALYSIS_DIR
# Every guard writes a diagnostic CSV to LOG_DIR before stopping (guard_fail()).
# The steps set FIG_DIR, LOG_DIR and ANALYSIS_DIR to their own folders after this file is sourced.
# ---------------------------------------------------------------------------------------------

HOUSE_VERSION <- "HOUSE_FUNCTIONS_v02"
`%||%` <- function(a, b) if (is.null(a)) b else a

## 2. file_hash ----------------------------------------------------------------------------------
file_hash <- function(p) digest::digest(file = p, algo = "sha256")

## 3. Export block ---------
# Repository root: never typed. Order: (1) the environment variable CETP_PROJECT_DIR; (2) the folder of this file when it is run with source(<path>), then its parents;
# (3) the working directory, then its parents. A folder counts as the root when it holds CETP-MA.Rproj and the folder analysis.
.cetp_up <- function(d, ok) {
  d <- normalizePath(d, winslash = "/", mustWork = FALSE)
  for (i in 1:12) { if (ok(d)) return(d); p <- dirname(d); if (identical(p, d)) break; d <- p }
  NA_character_
}
.cetp_script_dir <- function() {
  for (i in rev(seq_len(sys.nframe()))) {
    of <- tryCatch(get0("ofile", envir = sys.frame(i), inherits = FALSE), error = function(e) NULL)
    if (is.character(of) && length(of) == 1L && nzchar(of)) return(dirname(normalizePath(of, winslash = "/", mustWork = FALSE)))
  }
  NA_character_
}
.cetp_ok <- function(d) file.exists(file.path(d, "CETP-MA.Rproj")) && dir.exists(file.path(d, "analysis"))
PROJECT_DIR <- Sys.getenv("CETP_PROJECT_DIR", unset = "")
if (!nzchar(PROJECT_DIR)) {
  PROJECT_DIR <- NA_character_
  .sd <- .cetp_script_dir(); if (!is.na(.sd)) PROJECT_DIR <- .cetp_up(.sd, .cetp_ok)
  if (is.na(PROJECT_DIR)) PROJECT_DIR <- .cetp_up(getwd(), .cetp_ok)
}
if (is.na(PROJECT_DIR) || !dir.exists(PROJECT_DIR)) stop("repository root not found: run run_all.R, or set CETP_PROJECT_DIR to the folder that holds CETP-MA.Rproj")
PROJECT_DIR <- normalizePath(PROJECT_DIR, winslash = "/", mustWork = TRUE)
stopifnot(.cetp_ok(PROJECT_DIR))
rm(.cetp_up, .cetp_script_dir, .cetp_ok)
FIG_DIR      <- file.path(PROJECT_DIR, "analysis", "common", "FIGURES")
ANALYSIS_DIR <- file.path(PROJECT_DIR, "analysis", "common")
dir.create(FIG_DIR, showWarnings = FALSE, recursive = TRUE)
dir.create(ANALYSIS_DIR, showWarnings = FALSE, recursive = TRUE)

export_all <- function(draw_fun, stub, width = 10, height = 6) {
  paths <- c(
    tif = file.path(FIG_DIR, paste0(stub, "_1200dpi.tif")),
    png = file.path(FIG_DIR, paste0(stub, "_300dpi.png")),
    pdf = file.path(FIG_DIR, paste0(stub, ".pdf")))

  tiff(paths["tif"], width = width, height = height, units = "in", res = 1200,
       compression = "lzw", type = "cairo")
  draw_fun(); dev.off()

  png(paths["png"], width = width, height = height, units = "in", res = 300, type = "cairo")
  draw_fun(); dev.off()

  cairo_pdf(paths["pdf"], width = width, height = height)
  draw_fun(); dev.off()

  info <- file.info(paths)
  manifest <- file.path(FIG_DIR, "FIGURE_MANIFEST.txt")
  for (i in seq_along(paths)) {
    cat(sprintf("%s | %s | %d bytes | sha256:%s | %s\n",
                format(Sys.time(), "%Y-%m-%d %H:%M:%S"),
                basename(paths[i]), info$size[i], file_hash(paths[i]), R.version.string),
        file = manifest, append = TRUE)
  }
  cat(sprintf("%-52s %10.2f MB\n", basename(paths), info$size / 1024^2), sep = "")
  invisible(paths)
}

## 1. Constants (the remaining directories; PROJECT_DIR, FIG_DIR and ANALYSIS_DIR come from the block above) -------
QMD_DIR    <- file.path(PROJECT_DIR, "analysis")
LOG_DIR    <- file.path(ANALYSIS_DIR, "RENDER_LOGS")
DATA_DIR   <- file.path(PROJECT_DIR, "data")
TABLES_DIR <- file.path(PROJECT_DIR, "analysis", "common", "TABLES")
dir.create(LOG_DIR, showWarnings = FALSE, recursive = TRUE)

# House aesthetics (QMD_STANDARD_v02, sections 4 to 6; values read from the QMD example and the rulings D8, D10, D11)
HOUSE_COL_DIAMOND_FILL   <- "#87CEEB"
HOUSE_COL_DIAMOND_BORDER <- "#4682B4"
HOUSE_REFLINE <- list(col = "red", lty = 2, lwd = 1.5)
HOUSE_CEX     <- c(body = 0.92, footnote = 0.88, title = 1.05, subheader = 0.85)
HOUSE_PCH     <- 15
HOUSE_PSIZE   <- c(0.93, 1.86)          # square size range, linear in the min-max normalised sqrt(weight)
HOUSE_ROW_STEP <- 0.11
HOUSE_FIG_SIZES <- list(default = c(10, 6), forest_le8 = c(10, 5), km = c(10, 6), central = c(11, 9))   # D10, inches
HOUSE_HR_TICKS  <- c(0.5, 0.7, 1, 1.5, 2)                                                             # D11
HOUSE_HR_XLAB   <- "Hazard ratio (95% CI)"
HOUSE_HR_SIDE   <- c(left = "Favours CETP inhibitor", right = "Favours placebo")

hr_ticks <- function(lo, hi) {
  # ticks from the house set that cover [min(lo), max(hi)]; stops when the range leaves the set (house rules)
  lo <- min(lo, na.rm = TRUE); hi <- max(hi, na.rm = TRUE); t <- HOUSE_HR_TICKS
  if (lo < min(t) || hi > max(t))
    stop(sprintf("HR range [%.3f, %.3f] exceeds the house tick set {%s}: extend the tick set", lo, hi, paste(t, collapse = ", ")), call. = FALSE)
  t[t >= max(t[t <= lo]) & t <= min(t[t >= hi])]
}

## Common failure path: diagnostic CSV first, then stop ------------------------------------------
guard_fail <- function(analysis, guard, diag, msg) {
  stamp <- format(Sys.time(), "%Y%m%d_%H%M%S")
  f <- file.path(LOG_DIR, sprintf("%s_%s_FAIL_%s.csv", analysis, guard, stamp))
  utils::write.csv(diag, f, row.names = FALSE)
  stop(sprintf("%s | diagnostic CSV: %s", msg, f), call. = FALSE)
}

## 4. Guard (a): read and count --------------------------------------------------------------------
count_guard <- function(d, key = "trial", expect_k = NULL, expect_N = NULL, expect_events = NULL,
                        n_cols = NULL, event_cols = NULL, analysis = "unnamed", label = key) {
  # Rows with an empty key are dropped; "NR" is a real value: it is counted as an NR cell and never turned into 0.
  d <- d[!is.na(d[[key]]) & nzchar(trimws(as.character(d[[key]]))), , drop = FALSE]
  k <- nrow(d)
  num <- function(x) suppressWarnings(as.numeric(as.character(x)))
  N <- if (length(n_cols))     sum(num(unlist(d[n_cols])),     na.rm = TRUE) else NA_real_
  E <- if (length(event_cols)) sum(num(unlist(d[event_cols])), na.rm = TRUE) else NA_real_
  cells <- toupper(trimws(as.character(unlist(d[c(n_cols, event_cols)]))))
  nr_cells <- sum(cells == "NR", na.rm = TRUE)
  cat(sprintf("[guard a] %s: k = %d | N = %s | events = %s | NR cells among count columns = %d\n",
              label, k, format(N), format(E), nr_cells))
  ok <- c(k      = is.null(expect_k)      || k == expect_k,
          N      = is.null(expect_N)      || isTRUE(all.equal(N, expect_N)),
          events = is.null(expect_events) || isTRUE(all.equal(E, expect_events)))
  if (!all(ok)) {
    diag <- data.frame(check = names(ok), observed = c(k, N, E),
                       expected = c(expect_k %||% NA, expect_N %||% NA, expect_events %||% NA), pass = unname(ok))
    guard_fail(analysis, "guard_a_count", diag,
               sprintf("read-and-count guard failed for %s on: %s", label, paste(names(ok)[!ok], collapse = ", ")))
  }
  stopifnot(all(ok))
  invisible(d)
}

read_sheet <- function(path, sheet, ...) {
  # DP-11 data layout: headers on row 1. Everything is read as text so that "NR" survives; the QMD converts
  # the numeric columns it uses with num_col(), which reports how many NR cells it met.
  if (!file.exists(path)) stop("tier-3 file not found: ", path, call. = FALSE)
  d <- as.data.frame(readxl::read_excel(path, sheet = sheet, col_types = "text"))
  count_guard(d, ..., label = paste0(basename(path), " / ", sheet))
}

num_col <- function(x, name = deparse(substitute(x))) {
  x <- trimws(as.character(x)); nr <- sum(toupper(x) == "NR", na.rm = TRUE)
  v <- suppressWarnings(as.numeric(x))
  bad <- sum(is.na(v) & !is.na(x) & toupper(x) != "NR")
  if (bad > 0) stop(sprintf("column %s: %d cell(s) are neither numeric nor NR", name, bad), call. = FALSE)
  if (nr > 0) cat(sprintf("[num_col] %s: %d NR cell(s) kept as NA for computation, reported here, never as 0\n", name, nr))
  v
}

## 5. Guard (b): geometry ----------------------------------------------------------------------------
.GEOM <- new.env(parent = emptyenv())
geom_reset  <- function(stub) { .GEOM$stub <- stub; .GEOM$rows <- list(); invisible(NULL) }
geom_record <- function(kind, label, x0, x1, y0, y1) {
  .GEOM$rows[[length(.GEOM$rows) + 1]] <- data.frame(kind = kind, label = as.character(label),
                                                     x0 = x0, x1 = x1, y0 = y0, y1 = y1, stringsAsFactors = FALSE)
  invisible(NULL)
}
# Wrappers: draw with base graphics and register the bounding box in user coordinates (strwidth / strheight).
g_text <- function(x, y, labels, cex = 1, font = 1, adj = NULL, pos = NULL, offset = 0.5, ...) {
  graphics::text(x, y, labels, cex = cex, font = font, adj = adj, pos = pos, offset = offset, ...)
  labels <- as.character(labels); n <- max(length(x), length(y), length(labels))
  x <- rep_len(x, n); y <- rep_len(y, n); labels <- rep_len(labels, n)
  for (i in seq_len(n)) {
    w <- graphics::strwidth(labels[i], cex = cex, font = font)
    h <- graphics::strheight(labels[i], cex = cex, font = font)
    ax <- 0.5; ay <- 0.5
    if (!is.null(adj)) { ax <- adj[1]; ay <- if (length(adj) > 1) adj[2] else 0.5 }
    x0 <- x[i] - ax * w; y0 <- y[i] - ay * h
    if (!is.null(pos)) {                                  # pos overrides adj; offset approximated by 'offset' em widths
      off <- offset * graphics::strwidth("m", cex = cex, font = font)
      if (pos == 4) { x0 <- x[i] + off;      y0 <- y[i] - h / 2 }
      if (pos == 2) { x0 <- x[i] - off - w;  y0 <- y[i] - h / 2 }
      if (pos == 3) { x0 <- x[i] - w / 2;    y0 <- y[i] + off }
      if (pos == 1) { x0 <- x[i] - w / 2;    y0 <- y[i] - off - h }
    }
    geom_record("text", labels[i], x0, x0 + w, y0, y0 + h)
  }
  invisible(NULL)
}
g_mtext <- function(text, side = 1, line = 0, at = NA, adj = NA, cex = 1, font = 1, ...) {
  graphics::mtext(text, side = side, line = line, at = at, adj = adj, cex = cex, font = font, ...)
  # Approximate box: margin lines are par("csi") inches high; the text occupies the strheight below (side 1) or
  # above (side 3) line 'line'. The PNG re-read is the authority; this box is the early warning.
  usr <- graphics::par("usr"); din <- graphics::par("din"); plt <- graphics::par("plt"); csi <- graphics::par("csi")
  w    <- graphics::strwidth(text, cex = cex, font = font)
  h_in <- graphics::strheight(text, units = "inches", cex = cex, font = font)
  if (is.na(at)) at <- mean(usr[1:2])
  a <- if (is.na(adj)) 0.5 else adj
  x0 <- at - a * w
  if (side == 1) {
    top <- plt[3] - (line * csi) / din[2]; bot <- top - h_in / din[2]
  } else if (side == 3) {
    bot <- plt[4] + (line * csi) / din[2]; top <- bot + h_in / din[2]
  } else {
    stop("g_mtext: only sides 1 and 3 are registered", call. = FALSE)
  }
  y0 <- graphics::grconvertY(bot, "ndc", "user"); y1 <- graphics::grconvertY(top, "ndc", "user")
  geom_record("mtext", text, x0, x0 + w, y0, y1)
  invisible(NULL)
}
g_segments <- function(x0, y0, x1, y1, label = "segments", ...) {
  graphics::segments(x0, y0, x1, y1, ...)
  geom_record("segments", label, min(x0, x1), max(x0, x1), min(y0, y1), max(y0, y1))
  invisible(NULL)
}
g_rect <- function(xleft, ybottom, xright, ytop, label = "rect", ...) {
  graphics::rect(xleft, ybottom, xright, ytop, ...)
  geom_record("rect", label, min(xleft, xright), max(xleft, xright), min(ybottom, ytop), max(ybottom, ytop))
  invisible(NULL)
}
check_geometry <- function(margin_in = 0.10, analysis = "unnamed") {
  # Every registered box must lie inside the device minus the declared margin. Elements drawn by
  # metafor::forest() itself are not registered here; the PNG re-read covers them.
  rows <- if (length(.GEOM$rows)) do.call(rbind, .GEOM$rows) else
    data.frame(kind = character(0), label = character(0), x0 = numeric(0), x1 = numeric(0), y0 = numeric(0), y1 = numeric(0))
  din <- graphics::par("din")
  xl <- graphics::grconvertX(c(margin_in / din[1], 1 - margin_in / din[1]), "ndc", "user")
  yl <- graphics::grconvertY(c(margin_in / din[2], 1 - margin_in / din[2]), "ndc", "user")
  rows$pass <- rows$x0 >= xl[1] & rows$x1 <= xl[2] & rows$y0 >= yl[1] & rows$y1 <= yl[2]
  rows$device_in <- paste(format(din), collapse = " x "); rows$margin_in <- margin_in
  rows$limit_x0 <- xl[1]; rows$limit_x1 <- xl[2]; rows$limit_y0 <- yl[1]; rows$limit_y1 <- yl[2]
  utils::write.csv(rows, file.path(LOG_DIR, paste0(.GEOM$stub %||% analysis, "_AS_DRAWN.csv")), row.names = FALSE)
  cat(sprintf("[guard b] geometry: %d element(s) registered, %d outside the device minus %.2f in\n",
              nrow(rows), sum(!rows$pass), margin_in))
  if (any(!rows$pass))
    guard_fail(analysis, "guard_b_geometry", rows[!rows$pass, ],
               sprintf("geometric guard: %d element(s) exceed the device minus %.2f in margin", sum(!rows$pass), margin_in))
  invisible(rows)
}
png_border_guard <- function(png_path, analysis = "unnamed", stub = NULL, n_lines = 3, tol = 1e-6) {
  img <- png::readPNG(png_path)
  if (length(dim(img)) == 2) img <- array(img, c(dim(img), 1))
  h <- dim(img)[1]; w <- dim(img)[2]; ch <- min(dim(img)[3], 3)     # RGB only; alpha ignored
  ink <- function(sub) sum(sub < 1 - tol)
  res <- data.frame(edge = c("top", "bottom", "left", "right"),
                    ink_pixels = c(ink(img[1:n_lines, , 1:ch, drop = FALSE]),
                                   ink(img[(h - n_lines + 1):h, , 1:ch, drop = FALSE]),
                                   ink(img[, 1:n_lines, 1:ch, drop = FALSE]),
                                   ink(img[, (w - n_lines + 1):w, 1:ch, drop = FALSE])),
                    width_px = w, height_px = h, lines_checked = n_lines, file = basename(png_path))
  utils::write.csv(res, file.path(LOG_DIR, paste0(stub %||% tools::file_path_sans_ext(basename(png_path)), "_AS_READ.csv")),
                   row.names = FALSE)
  cat(sprintf("[guard b] PNG re-read %s (%d x %d px): ink on outer %d lines = %s\n", basename(png_path), w, h, n_lines,
              paste(res$edge, res$ink_pixels, sep = ":", collapse = " ")))
  if (any(res$ink_pixels > 0))
    guard_fail(analysis, "guard_b_png", res, sprintf("PNG re-read: ink touches the outer %d rows/columns of %s", n_lines, basename(png_path)))
  invisible(res)
}
export_with_guards <- function(draw_fun, stub, width = 10, height = 6, analysis = stub, margin_in = 0.10) {
  # export_all() stays unchanged; the guards wrap it: geometry inside every device, PNG re-read after.
  wrapped <- function() { geom_reset(stub); draw_fun(); check_geometry(margin_in, analysis) }
  paths <- export_all(wrapped, stub, width, height)
  png_border_guard(paths[["png"]], analysis, stub)
  invisible(paths)
}

## 6. Guard (c): reproduction ---------------------------------------------------------------------------
.REPRO <- new.env(parent = emptyenv()); .REPRO$rows <- list()
assert_repro <- function(name, value, target, tol = 1e-6, analysis = "unnamed") {
  value <- as.numeric(value)[1]; target <- as.numeric(target)[1]
  delta <- abs(value - target); ok <- is.finite(delta) && delta <= tol
  .REPRO$rows[[length(.REPRO$rows) + 1]] <- data.frame(name = name, value = value, target = target, tol = tol,
                                                        delta = delta, pass = ok, stringsAsFactors = FALSE)
  cat(sprintf("[guard c] %-34s value = %-14.8g target = %-14.8g delta = %-9.3g tol = %-7.3g %s\n",
              name, value, target, delta, tol, if (ok) "OK" else "NOT REPRODUCED"))
  if (!ok)
    guard_fail(analysis, "guard_c_reproduction", do.call(rbind, .REPRO$rows),
               sprintf("reproduction guard: '%s' = %.8g does not reproduce the target %.8g (tol %.3g). STOP and report; never adjust the data.",
                       name, value, target, tol))
  invisible(ok)
}
repro_table <- function() if (length(.REPRO$rows)) do.call(rbind, .REPRO$rows) else NULL

## 7. Session info --------------------------------------------------------------------------------------
write_session_info <- function(analysis) {
  f     <- file.path(ANALYSIS_DIR, paste0("SESSION_INFO_", analysis, ".txt"))
  lock  <- file.path(PROJECT_DIR, "renv.lock")
  house <- file.path(QMD_DIR, "common", paste0(HOUSE_VERSION, ".R"))
  out <- c(paste0("SESSION_INFO_", analysis, ".txt | CETP-MA | package versions of this run"),
           paste("timestamp        :", format(Sys.time(), "%Y-%m-%d %H:%M:%S %Z")),
           paste("R                :", R.version.string),
           paste("house file       :", HOUSE_VERSION,
                 if (file.exists(house)) paste("| sha256", file_hash(house)) else "| file not found at the expected path"),
           paste("renv.lock sha256 :", if (file.exists(lock)) file_hash(lock) else "renv.lock not found"),
           "seed             : 20260902 (declared in the first chunk of every QMD)",
           "", utils::capture.output(utils::sessionInfo()))
  writeLines(out, f)
  cat("Wrote", f, "\n")
  invisible(f)
}

cat(sprintf("%s loaded | PROJECT_DIR = %s\n", HOUSE_VERSION, PROJECT_DIR))
