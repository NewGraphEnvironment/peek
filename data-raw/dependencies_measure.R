# Measure every candidate dependency in data-raw/dependencies_candidates.csv (peek#7).
#
# One process, nothing installed beyond gh, httr2 and jsonlite. It reads CRAN (crandb, check
# results, download logs, the package database), codecov and GitHub, and writes:
#   research/dependencies.csv                      one row per candidate
#   data-raw/logs/dependencies_measure/<date>_...  what was read, and what could not be
#
# Run from the repo root:  Rscript data-raw/dependencies_measure.R
# A row with package `own:<role>` is the option of writing our own; it has nothing to measure.

as_of <- Sys.Date()
since <- as_of - 365
window_response <- as_of - 730
sweep_repos <- 3 # a commit (owner, day, message) seen in this many candidate repos is a sweep

dir_log <- "data-raw/logs/dependencies_measure"
dir.create(dir_log, recursive = TRUE, showWarnings = FALSE)
path_log <- file.path(dir_log, format(as_of, "%Y%m%d_dependencies_measure_candidates.txt"))
unlink(path_log)
say <- function(...) {
  line <- paste0(...)
  cat(line, "\n", sep = "")
  cat(line, "\n", sep = "", file = path_log, append = TRUE)
}
# A failed read is a value with its reason, never a silent NA.
try_read <- function(what, expr) {
  tryCatch(expr, error = function(e) {
    say("  could not read ", what, ": ", sub("\n.*", "", conditionMessage(e)))
    NULL
  })
}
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

cand <- utils::read.csv("data-raw/dependencies_candidates.csv", na.strings = "", strip.white = TRUE)
stopifnot(!anyDuplicated(cand$package), all(!is.na(cand$role)))
say("dependencies_measure: ", nrow(cand), " candidates, as of ", as_of, ", commits since ", since)
gh_who <- try_read("the GitHub login", gh::gh("/rate_limit")$resources$core$remaining)
say("GitHub core requests remaining at start: ", or_na(gh_who))

# ---- CRAN, read once for every package ---------------------------------------------------
cran_db <- tools::CRAN_package_db()
cran_checks <- tools::CRAN_check_results()
revdeps <- tools::package_dependencies(
  cand$package, db = cran_db, which = c("Depends", "Imports", "LinkingTo"), reverse = TRUE
)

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
    downloads_year = if (is.null(dl)) NA_real_ else dl[[1]]$downloads,
    revdeps_strong = length(revdeps[[pkg]]),
    licence = row$License,
    needs_compilation = row$NeedsCompilation,
    system_requirements = gsub("\\s+", " ", or_na(row$SystemRequirements)),
    linking_to = gsub("\\s+", " ", or_na(row$LinkingTo)),
    cran_repo = if (length(hit)) sub("\\.git$", "", sub("github\\.com/", "", hit)) else NA_character_
  )
}

# Every package a candidate needs installed, and the system libraries those bring: a
# package's own SystemRequirements misses what its imports need (rjags brings JAGS).
strong <- c("Depends", "Imports", "LinkingTo")
measure_deps <- function(pkg, repo_deps) {
  direct <- if (pkg %in% cran_db$Package) pkg else repo_deps
  if (length(direct) == 0) {
    return(list(deps_recursive = NA_integer_, system_requirements_deps = NA_character_))
  }
  deep <- unlist(tools::package_dependencies(direct, db = cran_db, which = strong, recursive = TRUE))
  needed <- setdiff(unique(c(direct, deep)), pkg)
  req <- cran_db$SystemRequirements[match(needed, cran_db$Package)]
  keep <- !is.na(req) & nzchar(req)
  list(
    deps_recursive = length(needed),
    system_requirements_deps = if (any(keep)) {
      paste0(needed[keep], " (", gsub("\\s+", " ", req[keep]), ")", collapse = "; ")
    } else {
      NA_character_
    }
  )
}

# ---- GitHub -------------------------------------------------------------------------------
gql_response <- "
query($o: String!, $r: String!) {
  repository(owner: $o, name: $r) {
    issues(last: 50) { nodes { createdAt author { login }
      comments(first: 10) { nodes { createdAt author { login __typename } } } } }
    pullRequests(last: 50) { nodes { createdAt mergedAt author { login }
      comments(first: 10) { nodes { createdAt author { login __typename } } }
      reviews(first: 5) { nodes { createdAt author { login __typename } } } } }
  }
}"
as_time <- function(x) as.POSIXct(x, format = "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")

# Days to the first reply from someone other than the author, for items an outsider opened.
first_response_days <- function(node, insiders) {
  author <- or_na(node$author$login)
  if (is.na(author) || author %in% insiders || as.Date(as_time(node$createdAt)) < window_response) {
    return(NULL)
  }
  replies <- c(node$comments$nodes, node$reviews$nodes)
  replies <- Filter(function(r) {
    !is.null(r$author) && r$author$login != author && r$author$`__typename` != "Bot"
  }, replies)
  times <- vapply(replies, function(r) as.numeric(as_time(r$createdAt)), numeric(1))
  if (!is.null(node$mergedAt)) times <- c(times, as.numeric(as_time(node$mergedAt)))
  if (length(times) == 0) {
    return(NA_real_)
  }
  (min(times) - as.numeric(as_time(node$createdAt))) / 86400
}

measure_github <- function(repo, pkg) {
  parts <- strsplit(repo, "/", fixed = TRUE)[[1]]
  owner <- parts[1]
  name <- parts[2]
  meta <- try_read(paste("repo", repo), gh::gh("/repos/{o}/{r}", o = owner, r = name))
  if (is.null(meta)) {
    return(list(gh_found = FALSE))
  }
  repo_now <- meta$full_name # after a rename or transfer, the name GitHub answers with
  owner <- meta$owner$login
  name <- meta$name
  commits <- try_read(paste("commits of", repo), gh::gh(
    "/repos/{o}/{r}/commits", o = owner, r = name, since = format(since, "%Y-%m-%dT00:00:00Z"),
    per_page = 100, .limit = Inf
  ))
  commits <- if (is.null(commits)) list() else commits
  commit_frame <- data.frame(
    repo = rep(repo_now, length(commits)),
    owner = rep(owner, length(commits)),
    day = vapply(commits, function(x) substr(or_na(x$commit$author$date), 1, 10), character(1)),
    message = vapply(commits, function(x) first_line(or_na(x$commit$message)), character(1)),
    login = vapply(commits, function(x) or_na(x$author$login), character(1)),
    bot = vapply(commits, function(x) {
      who <- paste(or_na(x$author$login), or_na(x$author$type), or_na(x$commit$author$name))
      grepl("\\[bot\\]|\\bBot\\b|github-actions|dependabot", who)
    }, logical(1))
  )
  releases <- try_read(paste("releases of", repo), gh::gh(
    "/repos/{o}/{r}/releases", o = owner, r = name, per_page = 100
  ))
  tags <- try_read(paste("tags of", repo), gh::gh(
    "/repos/{o}/{r}/tags", o = owner, r = name, per_page = 100, .limit = Inf
  ))
  tree <- try_read(paste("tree of", repo), gh::gh(
    "/repos/{o}/{r}/git/trees/{b}", o = owner, r = name, b = meta$default_branch, recursive = 1
  ))
  paths <- if (is.null(tree)) character(0) else vapply(tree$tree, function(x) x$path, character(1))
  desc <- try_read(paste("DESCRIPTION of", repo), gh::gh(
    "/repos/{o}/{r}/contents/DESCRIPTION", o = owner, r = name,
    .accept = "application/vnd.github.raw"
  ))
  # A raw-accept request returns the file's bytes, not a list.
  dcf <- if (is.null(desc)) NULL else read.dcf(textConnection(rawToChar(unclass(desc))))
  field <- function(f) if (!is.null(dcf) && f %in% colnames(dcf)) gsub("\\s+", " ", dcf[1, f]) else NA_character_
  insiders <- unique(stats::na.omit(commit_frame$login[!commit_frame$bot]))
  resp <- try_read(paste("issues of", repo), {
    ans <- gh::gh_gql(gql_response, variables = list(o = owner, r = name))
    if (!is.null(ans$errors)) stop(ans$errors[[1]]$message)
    ans
  })
  nodes <- c(resp$data$repository$issues$nodes, resp$data$repository$pullRequests$nodes)
  days <- unlist(lapply(nodes, first_response_days, insiders = insiders))
  cov <- try_read(paste("coverage of", repo), get_json(sprintf(
    "https://api.codecov.io/api/v2/github/%s/repos/%s/", owner, name
  )))
  ru <- try_read(paste("r-universe for", pkg), get_json(sprintf(
    "https://%s.r-universe.dev/api/packages/%s", tolower(owner), pkg
  )))
  dep_text <- paste(stats::na.omit(c(field("Depends"), field("Imports"), field("LinkingTo"))), collapse = ",")
  dep_names <- trimws(sub("\\(.*", "", strsplit(dep_text, ",", fixed = TRUE)[[1]]))
  rel_dates <- vapply(releases %||% list(), function(x) substr(or_na(x$published_at), 1, 10), character(1))
  list(
    gh_found = TRUE,
    repo = repo_now,
    visibility = or_na(meta$visibility),
    r_universe = !is.null(ru),
    r_universe_usedby = if (is.null(ru) || is.null(ru$`_usedby`)) NA_integer_ else as.integer(ru$`_usedby`),
    repo_deps = setdiff(dep_names[nzchar(dep_names)], "R"),
    fork = isTRUE(meta$fork),
    archived = isTRUE(meta$archived),
    mirror = identical(tolower(owner), "cran"),
    description_package = field("Package"),
    repo_version = field("Version"),
    repo_licence = field("License"),
    repo_system_requirements = field("SystemRequirements"),
    repo_linking_to = field("LinkingTo"),
    has_src = any(grepl("^src/", paths)),
    test_files = sum(grepl("^(tests|inst/tinytest)/.*\\.[Rr]$", paths)),
    has_news = any(grepl("^NEWS(\\.md)?$", paths)),
    coverage_pct = if (is.null(cov) || is.null(cov$totals$coverage)) NA_real_ else round(cov$totals$coverage, 1),
    coverage_stamp = if (is.null(cov) || is.null(cov$totals$coverage)) {
      NA_character_
    } else {
      substr(or_na(cov$updatestamp), 1, 10)
    },
    releases = length(releases %||% list()),
    release_latest = if (length(rel_dates)) max(rel_dates) else NA_character_,
    tags = length(tags %||% list()),
    last_push = substr(meta$pushed_at, 1, 10),
    response_read = !is.null(resp),
    outside_items = length(days),
    outside_answered = sum(!is.na(days)),
    response_days_median = if (any(!is.na(days))) round(stats::median(days, na.rm = TRUE), 1) else NA_real_,
    commits = commit_frame
  )
}

# ---- every candidate ----------------------------------------------------------------------
rows <- vector("list", nrow(cand))
commit_all <- list()
for (i in seq_len(nrow(cand))) {
  pkg <- cand$package[i]
  say("[", i, "/", nrow(cand), "] ", pkg)
  if (startsWith(pkg, "own:")) {
    rows[[i]] <- list(package = pkg)
    next
  }
  cran <- measure_cran(pkg)
  repo <- if (!is.na(cand$repo[i])) cand$repo[i] else cran$cran_repo %||% NA_character_
  gh_part <- if (is.na(repo)) {
    say("  no GitHub repo named by the candidate list or by CRAN")
    list(gh_found = FALSE)
  } else {
    measure_github(repo, pkg)
  }
  commit_all[[pkg]] <- gh_part$commits
  deps <- measure_deps(pkg, gh_part$repo_deps)
  gh_part$commits <- NULL
  gh_part$repo_deps <- NULL
  rows[[i]] <- c(list(package = pkg), cran, gh_part, deps)
}

# ---- sweeps: one commit landing in many of an owner's repos on one day --------------------
commit_all <- do.call(rbind, commit_all)
# The same change lands with a different pull request number, tier or version in each repo,
# so compare messages with parentheticals and digits removed.
message_stem <- trimws(gsub("[0-9]+", "", gsub("\\([^)]*\\)", "", commit_all$message)))
key <- paste(commit_all$owner, commit_all$day, message_stem, sep = "\r")
n_repos <- tapply(commit_all$repo, key, function(x) length(unique(x)))
commit_all$sweep <- !commit_all$bot & n_repos[key] >= sweep_repos
per_repo <- function(flag) tapply(flag, commit_all$repo, sum)
people <- per_repo(!commit_all$bot & !commit_all$sweep)
authors <- tapply(
  ifelse(commit_all$bot | commit_all$sweep, NA, commit_all$login), commit_all$repo,
  function(x) length(unique(stats::na.omit(x)))
)
months <- tapply(
  ifelse(commit_all$bot | commit_all$sweep, NA, substr(commit_all$day, 1, 7)), commit_all$repo,
  function(x) length(unique(stats::na.omit(x)))
)
bots <- per_repo(commit_all$bot)
sweeps <- per_repo(commit_all$sweep)

cols <- c(
  "package", "role", "origin", "on_cran", "cran_version", "cran_published", "cran_checks",
  "cran_flavors", "downloads_year", "revdeps_strong", "licence", "needs_compilation",
  "system_requirements", "linking_to", "deps_recursive", "system_requirements_deps",
  "gh_found", "repo", "visibility", "r_universe", "r_universe_usedby", "fork", "archived", "mirror",
  "description_package", "repo_version", "repo_licence", "repo_system_requirements",
  "repo_linking_to", "has_src", "test_files", "has_news", "coverage_pct", "coverage_stamp", "releases",
  "release_latest", "tags", "last_push", "commits_people", "commit_authors", "commit_months",
  "commits_bot", "commits_sweep", "response_read", "outside_items", "outside_answered", "response_days_median"
)
pick <- function(row, col) if (is.null(row[[col]])) NA else row[[col]]
out <- do.call(rbind, lapply(seq_along(rows), function(i) {
  row <- rows[[i]]
  row$role <- cand$role[i]
  row$origin <- cand$origin[i]
  counted <- !is.null(row$repo) && isTRUE(row$gh_found)
  zero <- function(x) if (!counted) NA else if (is.na(x[row$repo])) 0L else as.integer(x[row$repo])
  row$commits_people <- zero(people)
  row$commit_authors <- zero(authors)
  row$commit_months <- zero(months)
  row$commits_bot <- zero(bots)
  row$commits_sweep <- zero(sweeps)
  as.data.frame(lapply(stats::setNames(cols, cols), function(col) pick(row, col)))
}))
stopifnot(nrow(out) == nrow(cand), identical(out$package, cand$package))
dir.create("research", showWarnings = FALSE)
utils::write.csv(out, "research/dependencies.csv", row.names = FALSE, na = "")
say("wrote research/dependencies.csv: ", nrow(out), " rows, ", sum(out$on_cran %in% TRUE),
    " on CRAN, ", sum(out$gh_found %in% TRUE), " with a GitHub repo read")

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
  if (is.null(repos)) next
  live <- Filter(function(x) !isTRUE(x$archived) && !isTRUE(x$private), repos)
  pushed <- table(vapply(live, function(x) substr(x$pushed_at, 1, 10), character(1)))
  top <- utils::head(sort(pushed, decreasing = TRUE), 5)
  say("last-push day of ", org, "'s ", length(live), " public repos that are not archived, top 5: ",
      paste(names(top), top, sep = " x", collapse = "; "))
}
say("GitHub core requests remaining at end: ", or_na(try_read("rate", gh::gh("/rate_limit")$resources$core$remaining)))
