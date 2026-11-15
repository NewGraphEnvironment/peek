# Measure every candidate dependency in data-raw/dependencies_candidates.csv (peek#7).
#
# One process, nothing installed beyond gh, httr2 and jsonlite. It reads CRAN (the package
# database, check results, download logs), r-universe, Codecov and GitHub, and writes:
#   research/dependencies.csv                      one row per candidate
#   data-raw/logs/dependencies_measure/<date>_...  what was read, and what could not be
#
# Run from the repo root:  Rscript data-raw/dependencies_measure.R
# A row with package `own:<role>` is the option of writing our own; it has nothing to measure.
#
# A read that fails is written as missing, never as a zero or an absence: each `*_read` column
# and every empty cell beside it says "not measured", and the log says why.

options(timeout = 300) # CRAN's package database is read through url(), which stops at 60 s

as_of <- Sys.Date()
since <- as_of - 365
window_response <- as_of - 730
stale_cran <- as_of - 730 # a CRAN release older than this, with no commit by a person, is unmaintained
sweep_repos <- 3 # a commit (owner, day, message) seen in this many candidate repos is a sweep
bot_pattern <- "\\[bot\\]|\\bBot\\b|github-actions|dependabot|-bot$"
# What a user installs apart from R packages even where CRAN ships binaries.
separate_install <- c(
  JAGS = "JAGS|rjags|jagsUI", "Stan toolchain" = "rstan|StanHeaders|cmdstanr",
  ExifTool = "ExifTool", Python = "Python"
)

dir_log <- "data-raw/logs/dependencies_measure"
dir.create(dir_log, recursive = TRUE, showWarnings = FALSE)
path_log <- file.path(dir_log, format(as_of, "%Y%m%d_dependencies_measure_candidates.txt"))
unlink(path_log)
say <- function(...) {
  line <- paste0(...)
  cat(line, "\n", sep = "")
  cat(line, "\n", sep = "", file = path_log, append = TRUE)
}
# A failed read comes back as a marked object, so the caller cannot take it for "nothing there".
try_read <- function(what, expr) {
  tryCatch(expr, error = function(e) {
    say("  could not read ", what, ": ", sub("\n.*", "", conditionMessage(e)))
    structure(list(), class = "read_failed")
  })
}
failed <- function(x) inherits(x, "read_failed")
get_json <- function(url) {
  resp <- httr2::request(url) |>
    httr2::req_user_agent("r-package-survey") |>
    httr2::req_timeout(60) |>
    httr2::req_error(is_error = function(r) FALSE) |>
    httr2::req_perform()
  # 404 is an answer (not there). Anything else that is not 200 is a failed read, and is
  # raised so that it is logged, not taken for "not there".
  status <- httr2::resp_status(resp)
  if (status == 404) {
    return(NULL)
  }
  if (status != 200) {
    stop("HTTP ", status, " from ", url)
  }
  httr2::resp_body_json(resp)
}
or_na <- function(x) if (is.null(x) || length(x) == 0) NA_character_ else as.character(x)[[1]]
first_line <- function(x) sub("\n.*", "", x)
squash <- function(x) gsub("\\s+", " ", x)

cand <- utils::read.csv("data-raw/dependencies_candidates.csv", na.strings = "", strip.white = TRUE)
stopifnot(!anyDuplicated(cand$package), all(!is.na(cand$role)))
say("dependencies_measure: ", nrow(cand), " candidates, as of ", as_of, ", commits since ", since)
rate <- function() {
  left <- try_read("the GitHub rate limit", gh::gh("/rate_limit")$resources$core$remaining)
  if (failed(left)) "not read" else as.character(left)
}
say("GitHub core requests remaining at start: ", rate())

# ---- CRAN, read once for every package ---------------------------------------------------
cran_db <- tools::CRAN_package_db()
cran_checks <- tools::CRAN_check_results()
strong <- c("Depends", "Imports", "LinkingTo")
revdeps <- tools::package_dependencies(cand$package, db = cran_db, which = strong, reverse = TRUE)
# Base and recommended packages come with R, so installing a candidate does not install them.
ships_with_r <- c(
  rownames(utils::installed.packages(priority = "base")),
  cran_db$Package[cran_db$Priority %in% "recommended"]
)
stopifnot(all(c("stats", "utils", "MASS") %in% ships_with_r))

measure_cran <- function(pkg) {
  row <- cran_db[cran_db$Package == pkg, , drop = FALSE]
  if (nrow(row) == 0) {
    return(list(on_cran = FALSE))
  }
  row <- row[1, ]
  checks <- cran_checks[cran_checks$Package == pkg, , drop = FALSE]
  status <- table(factor(checks$Status, levels = c("OK", "NOTE", "WARNING", "ERROR", "FAILURE")))
  status <- status[status > 0]
  dl <- try_read(paste("downloads of", pkg), get_json(sprintf(
    "https://cranlogs.r-pkg.org/downloads/total/%s:%s/%s", since, as_of - 1, pkg
  )))
  links <- paste(row$URL, row$BugReports)
  hit <- regmatches(links, regexpr("github\\.com/[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+", links))
  list(
    on_cran = TRUE,
    cran_version = row$Version,
    cran_published = as.character(as.Date(row$Published)),
    cran_checks = paste(names(status), status, collapse = ", "),
    cran_flavors = nrow(checks),
    downloads_year = if (failed(dl) || is.null(dl)) NA_real_ else dl[[1]]$downloads,
    revdeps_strong = length(revdeps[[pkg]]),
    licence = row$License,
    needs_compilation = row$NeedsCompilation,
    system_requirements = squash(or_na(row$SystemRequirements)),
    linking_to = squash(or_na(row$LinkingTo)),
    cran_repo = if (length(hit)) sub("\\.git$", "", sub("github\\.com/", "", hit)) else NA_character_
  )
}

# ---- GitHub -------------------------------------------------------------------------------
gql_response <- "
query($o: String!, $r: String!) {
  repository(owner: $o, name: $r) {
    issues(last: 50) { nodes { createdAt author { login __typename }
      comments(first: 10) { nodes { createdAt author { login __typename } } } } }
    pullRequests(last: 50) { nodes { createdAt mergedAt author { login __typename }
      comments(first: 10) { nodes { createdAt author { login __typename } } }
      reviews(first: 5) { nodes { createdAt author { login __typename } } } } }
  }
}"
as_time <- function(x) as.POSIXct(x, format = "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
is_bot <- function(author) {
  identical(author$`__typename`, "Bot") || grepl(bot_pattern, or_na(author$login))
}

# Days to the first reply from someone else, for an item a person outside the repo opened.
# NULL: not an outside item. NA: an outside item nobody answered.
first_response_days <- function(node, insiders) {
  author <- or_na(node$author$login)
  outside <- !is.na(author) && !is_bot(node$author) && !(author %in% insiders) &&
    as.Date(as_time(node$createdAt)) >= window_response
  if (!outside) {
    return(NULL)
  }
  replies <- c(node$comments$nodes, node$reviews$nodes)
  replies <- Filter(function(r) !is.null(r$author) && r$author$login != author && !is_bot(r$author), replies)
  times <- vapply(replies, function(r) as.numeric(as_time(r$createdAt)), numeric(1))
  if (!is.null(node$mergedAt)) times <- c(times, as.numeric(as_time(node$mergedAt)))
  if (length(times) == 0) {
    return(NA_real_)
  }
  (min(times) - as.numeric(as_time(node$createdAt))) / 86400
}

measure_github <- function(repo, pkg) {
  parts <- strsplit(repo, "/", fixed = TRUE)[[1]]
  meta <- try_read(paste("repo", repo), gh::gh("/repos/{o}/{r}", o = parts[1], r = parts[2]))
  if (failed(meta)) {
    return(list(gh_found = FALSE))
  }
  repo_now <- meta$full_name # after a rename or transfer, the name GitHub answers with
  owner <- meta$owner$login
  name <- meta$name
  got <- list(
    gh_found = TRUE, repo = repo_now, visibility = or_na(meta$visibility),
    fork = isTRUE(meta$fork), archived = isTRUE(meta$archived),
    mirror = identical(tolower(owner), "cran"), last_push = substr(meta$pushed_at, 1, 10)
  )

  commits <- try_read(paste("commits of", repo), gh::gh(
    "/repos/{o}/{r}/commits", o = owner, r = name, since = format(since, "%Y-%m-%dT00:00:00Z"),
    per_page = 100, .limit = Inf
  ))
  got$commits_read <- !failed(commits)
  insiders <- character(0)
  if (got$commits_read) {
    login <- vapply(commits, function(x) or_na(x$author$login), character(1))
    person <- vapply(commits, function(x) or_na(x$commit$author$name), character(1))
    got$commits <- data.frame(
      repo = rep(repo_now, length(commits)),
      owner = rep(owner, length(commits)),
      day = vapply(commits, function(x) substr(or_na(x$commit$author$date), 1, 10), character(1)),
      message = vapply(commits, function(x) first_line(or_na(x$commit$message)), character(1)),
      # A commit whose email maps to no GitHub account has no login; its author is still a person.
      author = ifelse(is.na(login), paste("name:", person), login),
      bot = vapply(commits, function(x) {
        grepl(bot_pattern, paste(or_na(x$author$login), or_na(x$author$type), or_na(x$commit$author$name)))
      }, logical(1))
    )
    insiders <- unique(stats::na.omit(login[!got$commits$bot]))
  }

  releases <- try_read(paste("releases of", repo), gh::gh(
    "/repos/{o}/{r}/releases", o = owner, r = name, per_page = 100, .limit = Inf
  ))
  if (!failed(releases)) {
    dates <- vapply(releases, function(x) substr(or_na(x$published_at), 1, 10), character(1))
    dates <- dates[!is.na(dates)]
    got$releases <- length(releases)
    got$release_latest <- if (length(dates)) max(dates) else NA_character_
  }
  tags <- try_read(paste("tags of", repo), gh::gh(
    "/repos/{o}/{r}/tags", o = owner, r = name, per_page = 100, .limit = Inf
  ))
  if (!failed(tags)) got$tags <- length(tags)

  tree <- try_read(paste("tree of", repo), {
    ans <- gh::gh("/repos/{o}/{r}/git/trees/{b}", o = owner, r = name, b = meta$default_branch, recursive = 1)
    if (isTRUE(ans$truncated)) stop("the file listing was cut short")
    ans
  })
  if (!failed(tree)) {
    paths <- vapply(tree$tree, function(x) x$path, character(1))
    got$has_src <- any(grepl("^src/", paths))
    got$test_files <- sum(grepl("^(tests|inst/tinytest)/.*\\.[Rr]$", paths))
    got$has_news <- any(grepl("^(inst/)?NEWS(\\.md|\\.Rd)?$", paths))
  }

  desc <- try_read(paste("DESCRIPTION of", repo), gh::gh(
    "/repos/{o}/{r}/contents/DESCRIPTION", o = owner, r = name, .accept = "application/vnd.github.raw"
  ))
  if (!failed(desc)) {
    # A raw-accept request returns the file's bytes, not a list.
    dcf <- read.dcf(textConnection(rawToChar(unclass(desc))))
    field <- function(f) if (f %in% colnames(dcf)) squash(dcf[1, f]) else NA_character_
    got$description_package <- field("Package")
    got$repo_version <- field("Version")
    got$repo_licence <- field("License")
    got$repo_system_requirements <- field("SystemRequirements")
    dep_text <- paste(stats::na.omit(c(field("Depends"), field("Imports"), field("LinkingTo"))), collapse = ",")
    dep_names <- trimws(sub("\\(.*", "", strsplit(dep_text, ",", fixed = TRUE)[[1]]))
    got$repo_deps <- setdiff(dep_names[nzchar(dep_names)], "R")
  }

  resp <- try_read(paste("issues of", repo), {
    ans <- gh::gh_gql(gql_response, variables = list(o = owner, r = name))
    if (!is.null(ans$errors)) stop(ans$errors[[1]]$message)
    ans
  })
  # Without the commit authors an insider cannot be told from an outsider.
  got$response_read <- !failed(resp) && got$commits_read
  if (got$response_read) {
    nodes <- c(resp$data$repository$issues$nodes, resp$data$repository$pullRequests$nodes)
    days <- unlist(lapply(nodes, first_response_days, insiders = insiders))
    got$outside_items <- length(days)
    got$outside_answered <- sum(!is.na(days))
    got$response_days_median <- if (any(!is.na(days))) round(stats::median(days, na.rm = TRUE), 1) else NA_real_
  }

  cov <- try_read(paste("coverage of", repo), get_json(sprintf(
    "https://api.codecov.io/api/v2/github/%s/repos/%s/", owner, name
  )))
  got$coverage_read <- !failed(cov)
  if (got$coverage_read && !is.null(cov$totals$coverage)) {
    got$coverage_pct <- round(cov$totals$coverage, 1)
    got$coverage_stamp <- substr(or_na(cov$updatestamp), 1, 10)
  }
  ru <- try_read(paste("r-universe for", pkg), get_json(sprintf(
    "https://%s.r-universe.dev/api/packages/%s", tolower(owner), pkg
  )))
  if (!failed(ru)) {
    got$r_universe <- !is.null(ru)
    if (!is.null(ru$`_usedby`)) got$r_universe_usedby <- as.integer(ru$`_usedby`)
  }
  got
}

# ---- every candidate ----------------------------------------------------------------------
rows <- vector("list", nrow(cand))
commit_all <- list()
direct_of <- list() # a candidate that is not on CRAN -> the packages its DESCRIPTION needs
for (i in seq_len(nrow(cand))) {
  pkg <- cand$package[i]
  say("[", i, "/", nrow(cand), "] ", pkg)
  if (startsWith(pkg, "own:")) {
    rows[[i]] <- list(package = pkg)
    next
  }
  cran <- measure_cran(pkg)
  repo <- if (!is.na(cand$repo[i])) cand$repo[i] else or_na(cran$cran_repo)
  gh_part <- if (is.na(repo)) {
    say("  no GitHub repo named by the candidate list or by CRAN")
    list(gh_found = FALSE)
  } else {
    measure_github(repo, pkg)
  }
  commit_all[[pkg]] <- gh_part$commits
  if (!is.null(gh_part$repo_deps)) direct_of[[pkg]] <- gh_part$repo_deps
  gh_part$commits <- NULL
  gh_part$repo_deps <- NULL
  rows[[i]] <- c(list(package = pkg), cran, gh_part)
}

# ---- what installing a candidate installs --------------------------------------------------
# Followed through CRAN's database, and through the DESCRIPTION of any candidate that is not on
# CRAN. A package that is in neither is named in `deps_unresolved`: what it brings is unknown.
needed_by <- function(pkg, seen = character(0)) {
  if (pkg %in% ships_with_r) {
    return(list(pkgs = character(0), unresolved = character(0)))
  }
  if (pkg %in% cran_db$Package) {
    deep <- unlist(tools::package_dependencies(pkg, db = cran_db, which = strong, recursive = TRUE))
    return(list(pkgs = c(pkg, deep), unresolved = character(0)))
  }
  if (is.null(direct_of[[pkg]]) || pkg %in% seen) {
    return(list(pkgs = pkg, unresolved = pkg))
  }
  parts <- lapply(direct_of[[pkg]], needed_by, seen = c(seen, pkg))
  list(
    pkgs = c(pkg, unlist(lapply(parts, `[[`, "pkgs"))),
    unresolved = unlist(lapply(parts, `[[`, "unresolved"))
  )
}
measure_deps <- function(pkg) {
  if (!(pkg %in% cran_db$Package) && is.null(direct_of[[pkg]])) {
    return(list()) # nothing says what it needs
  }
  got <- needed_by(pkg)
  needed <- setdiff(unique(got$pkgs), c(pkg, ships_with_r))
  req <- cran_db$SystemRequirements[match(needed, cran_db$Package)]
  keep <- !is.na(req) & nzchar(req)
  unresolved <- unique(got$unresolved)
  list(
    deps_installed = length(needed),
    deps_unresolved = if (length(unresolved)) paste(unresolved, collapse = "; ") else NA_character_,
    system_requirements_deps = if (any(keep)) {
      paste0(needed[keep], " (", squash(req[keep]), ")", collapse = "; ")
    } else {
      NA_character_
    }
  )
}

# ---- sweeps: one commit landing in many of an owner's repos on one day --------------------
commit_all <- do.call(rbind, commit_all)
# The same change lands with a different pull request number, tier or version in each repo,
# so compare messages with parentheticals and digits removed.
message_stem <- trimws(gsub("[0-9]+", "", gsub("\\([^)]*\\)", "", commit_all$message)))
key <- paste(commit_all$owner, commit_all$day, message_stem, sep = "\r")
n_repos <- tapply(commit_all$repo, key, function(x) length(unique(x)))
commit_all$sweep <- !commit_all$bot & n_repos[key] >= sweep_repos
commit_all$person <- !commit_all$bot & !commit_all$sweep
count_in <- function(repo, flag) sum(flag[commit_all$repo == repo])
distinct_in <- function(repo, x) length(unique(x[commit_all$repo == repo & commit_all$person]))

# ---- the rule's clauses, applied to every candidate the same way ---------------------------
# Each clause that bars a candidate from *use* (research/dependencies.md, "The three verdicts").
rule_out <- function(row) {
  ours <- identical(row$role, "our own")
  licence <- if (isTRUE(row$on_cran)) row$licence else or_na(row$repo_licence)
  # c() first: paste() of fields that are all absent is zero-length, not "".
  needs <- paste(c(
    row$system_requirements, row$repo_system_requirements, row$system_requirements_deps,
    row$deps_unresolved
  ), collapse = " ")
  separate <- names(separate_install)[vapply(separate_install, grepl, logical(1), x = needs)]
  no_people <- isTRUE(row$commits_read) && identical(row$commits_people, 0L)
  old_cran <- !isTRUE(row$on_cran) || as.Date(row$cran_published) < stale_cran
  c(
    if (!isTRUE(row$on_cran) && !isTRUE(row$gh_found)) "no public source read",
    if (isTRUE(row$gh_found) || isTRUE(row$on_cran)) {
      if (is.na(licence) || grepl("^none", tolower(licence))) "no licence stated"
    },
    if (isTRUE(row$archived)) "archived",
    if (isTRUE(row$mirror) || (isTRUE(row$fork) && !isTRUE(row$cran_names_repo))) "a fork or mirror",
    if (isTRUE(row$on_cran) && grepl("ERROR|FAILURE", row$cran_checks)) "CRAN check error",
    if (no_people && old_cran) "unmaintained",
    if (length(separate)) paste("needs", paste(separate, collapse = " and ")),
    if (!isTRUE(row$on_cran) && !ours) "not on CRAN"
  )
}

cols <- c(
  "package", "role", "origin", "rule_out", "on_cran", "cran_version", "cran_published", "cran_checks",
  "cran_flavors", "downloads_year", "revdeps_strong", "licence", "needs_compilation",
  "system_requirements", "linking_to", "deps_installed", "deps_unresolved", "system_requirements_deps",
  "gh_found", "repo", "visibility", "cran_names_repo", "repo_behind_cran", "r_universe",
  "r_universe_usedby", "fork", "archived", "mirror", "description_package", "repo_version",
  "repo_licence", "repo_system_requirements", "has_src", "test_files", "has_news", "coverage_read",
  "coverage_pct", "coverage_stamp", "releases", "release_latest", "tags", "last_push", "commits_read",
  "commits_people", "commit_authors", "commit_months", "commits_bot", "commits_sweep", "response_read",
  "outside_items", "outside_answered", "response_days_median"
)
pick <- function(row, col) if (is.null(row[[col]])) NA else row[[col]]
out <- do.call(rbind, lapply(seq_along(rows), function(i) {
  row <- rows[[i]]
  row$role <- cand$role[i]
  row$origin <- cand$origin[i]
  if (!startsWith(row$package, "own:")) {
    row <- c(row, measure_deps(row$package))
    # Is the repo measured the package's home? CRAN naming it says yes; a repo whose version is
    # behind CRAN's is a copy the releases do not come from.
    if (isTRUE(row$gh_found) && isTRUE(row$on_cran)) {
      if (!is.na(row$cran_repo)) row$cran_names_repo <- identical(tolower(row$cran_repo), tolower(row$repo))
      if (!is.null(row$repo_version) && !is.na(row$repo_version)) {
        row$repo_behind_cran <- utils::compareVersion(row$repo_version, row$cran_version) < 0
      }
    }
    if (isTRUE(row$commits_read)) {
      row$commits_people <- count_in(row$repo, commit_all$person)
      row$commit_authors <- distinct_in(row$repo, commit_all$author)
      row$commit_months <- distinct_in(row$repo, substr(commit_all$day, 1, 7))
      row$commits_bot <- count_in(row$repo, commit_all$bot)
      row$commits_sweep <- count_in(row$repo, commit_all$sweep)
    }
    row$rule_out <- paste(rule_out(row), collapse = "; ")
  }
  as.data.frame(lapply(stats::setNames(cols, cols), function(col) pick(row, col)))
}))
stopifnot(nrow(out) == nrow(cand), identical(out$package, cand$package))
behind <- out$package[out$repo_behind_cran %in% TRUE]
if (length(behind)) {
  say("repo measured is behind CRAN, so it is not where releases come from: ", paste(behind, collapse = ", "))
}
dir.create("research", showWarnings = FALSE)
utils::write.csv(out, "research/dependencies.csv", row.names = FALSE, na = "")
say("wrote research/dependencies.csv: ", nrow(out), " rows, ", ncol(out), " columns, ",
    sum(out$on_cran %in% TRUE), " on CRAN, ", sum(out$gh_found %in% TRUE), " with a GitHub repo read")

# ---- the check on the sweep rule: an organisation pushing many repos on one day ------------
say("sweep commits (same owner, day and message in >= ", sweep_repos, " candidate repos):")
sw <- commit_all[commit_all$sweep, ]
if (nrow(sw) > 0) {
  by_day <- tapply(sw$repo, paste(sw$owner, sw$day), function(x) length(unique(x)))
  for (k in names(by_day)) say("  ", k, ": ", by_day[[k]], " candidate repos")
} else {
  say("  none")
}
for (org in names(which(table(commit_all$owner[!duplicated(commit_all$repo)]) >= sweep_repos))) {
  repos <- try_read(paste("repos of", org), gh::gh(
    "/users/{o}/repos", o = org, type = "owner", per_page = 100, .limit = Inf
  ))
  if (failed(repos)) next
  live <- Filter(function(x) !isTRUE(x$archived) && !isTRUE(x$private), repos)
  pushed <- table(vapply(live, function(x) substr(x$pushed_at, 1, 10), character(1)))
  top <- utils::head(sort(pushed, decreasing = TRUE), 5)
  say("last-push day of ", org, "'s ", length(live), " public repos that are not archived, top 5: ",
      paste(names(top), top, sep = " x", collapse = "; "))
}
say("GitHub core requests remaining at end: ", rate())
