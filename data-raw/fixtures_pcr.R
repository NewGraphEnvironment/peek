# The workbook the tests of the PCR readers read (peek#27): tests/testthat/fixtures/pcr.xlsx.
#
# Usage, from the package root:  Rscript data-raw/fixtures_pcr.R
#
# Made up. Its first two sheets, "long" and "wide", hold what a typed sheet holds and a CSV does
# not: numbers as numbers (a well and a sample numbered 100000, which R writes as 1e+05), dates as
# date cells, a result that is the text "NA" beside ones that are numbers, and a row with nothing in
# it between two others. The third, "twice", names a column twice, and the fourth, "title", has a
# title above its header. Needs openxlsx, which the package does not. A workbook carries the time it
# was written, so a rebuild changes its bytes.

day <- function(...) as.Date(c(...))
long <- list(
  pond = list("Otter", "Otter", NULL, "Heron", "Heron"),
  day = list(day("2026-06-01"), day("2026-06-01"), NULL, day("2026-06-15"), day("2026-06-15")),
  well = list(1, 2, NULL, 1, 100000),
  pcr = list(0, 1, NULL, "NA", 0)
)
wide <- list(
  pond = list("Otter", "Otter", NULL, "Heron"),
  sample = list(100000, 7, NULL, 7),
  day = list(day("2026-06-01"), day("2026-06-01"), NULL, day("2026-06-15")),
  pcr1 = list(0, 1, NULL, "NA"), pcr2 = list(0, "NA", NULL, 0), pcr3 = list(1, 1, NULL, 0)
)

# one cell at a time, so each keeps its own type
sheet_write <- function(wb, sheet, x) {
  openxlsx::addWorksheet(wb, sheet)
  for (j in seq_along(x)) {
    openxlsx::writeData(wb, sheet, names(x)[j], startCol = j, startRow = 1)
    for (i in seq_along(x[[j]])) {
      if (!is.null(x[[j]][[i]])) openxlsx::writeData(wb, sheet, x[[j]][[i]], startCol = j, startRow = 1 + i)
    }
  }
}
wb <- openxlsx::createWorkbook()
sheet_write(wb, "long", long)
sheet_write(wb, "wide", wide)
sheet_write(wb, "twice", list(pond = list("Otter"), day = list("s1"), well = list(1), pcr = list(0), pcr = list(1)))
title <- list(list("pond", "Otter"), list("day", "s1"), list("well", 1), list("pcr", 0))
names(title) <- c("Results 2026", "", "", "")
sheet_write(wb, "title", title)
openxlsx::saveWorkbook(wb, file.path("tests", "testthat", "fixtures", "pcr.xlsx"), overwrite = TRUE)
