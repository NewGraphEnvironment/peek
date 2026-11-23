# Merge the CSVs of logged runs made side by side, each model in its own clone, into this
# checkout's research/ (peek#12).
#
# Usage, from the package root, with each clone's research/recovery*.csv copied into
# <dir>/occ/, <dir>/ms/, <dir>/rem/ and <dir>/ovl/:
#   Rscript data-raw/recovery_run-merge.R <dir>
# A model whose directory is not there is left as the checkout has it, and said.
#
# The logged runs write their model's rows into the same CSVs, so runs made at once in one
# checkout would race. Made in separate clones, each clone's rows for its own model are put
# here by data-raw/recovery_run.R's own rule, in the order the runs would have gone one after
# another. recovery_tables.R then holds each bundle to its rows.
args <- commandArgs(TRUE)  # the directory holding occ/, ms/, rem/, ovl/, rich/ copies of research/
src <- args[1]
runs <- c(occupancy = "occ", multiscale = "ms", removal = "rem", overlap = "ovl", richness = "rich")
there <- dir.exists(file.path(src, runs))
if (!any(there)) stop("no clone's research/ under ", src, ": expected ", paste(runs, collapse = ", "))
for (model in names(runs)[!there]) cat("no", runs[[model]], "under", src, ":", model, "left as it is\n")
runs <- runs[there]
files <- c("recovery_designs.csv", "recovery.csv", "recovery_flags.csv", "recovery_gof.csv",
           "recovery_starts.csv", "recovery_states.csv")
read <- function(path) utils::read.csv(path, check.names = FALSE, stringsAsFactors = FALSE, na.strings = c("NA", ""))
for (model in names(runs)) {
  keep_others <- function(path, new) {
    if (file.exists(path)) {
      old <- read(path)
      others <- old[old$model != model, , drop = FALSE]
      cols <- union(names(old), names(new))
      for (k in setdiff(cols, names(others))) others[[k]] <- rep(NA, nrow(others))
      for (k in setdiff(cols, names(new))) new[[k]] <- rep(NA, nrow(new))
      new <- rbind(others[cols], new[cols])
      new <- new[order(match(new$model, unique(c(old$model, model)))), , drop = FALSE]
      rownames(new) <- NULL
      new[] <- lapply(new, function(v) if (is.character(v)) utils::type.convert(v, as.is = TRUE) else v)
    }
    utils::write.csv(new, path, row.names = FALSE, na = "")
    cat("wrote", path, "for", model, "\n")
  }
  for (f in files) {
    theirs <- read(file.path(src, runs[[model]], f))
    # a model's run writes its own rows and leaves the rest: a file it did not write holds no
    # new rows of it, and the checkout's are kept as they are
    mine <- theirs[theirs$model == model, , drop = FALSE]
    if (!nrow(mine)) next
    # only the columns that model fills, as its run's data frame had them
    mine <- mine[vapply(mine, function(v) !all(is.na(v)), logical(1)) | names(mine) == "model"]
    keep_others(file.path("research", f), mine)
  }
}
