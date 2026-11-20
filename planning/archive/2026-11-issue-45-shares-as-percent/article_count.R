# Render each article in a directory and count the words and lines of its prose: the text
# outside code blocks, as a reader sees it. Usage: Rscript count.R <dir> <label>
args <- commandArgs(trailingOnly = TRUE)
dir <- normalizePath(args[1])
label <- args[2]
out <- NULL
for (a in c("occupancy", "records")) {
  html <- rmarkdown::render(file.path(dir, paste0(a, ".Rmd")), output_dir = dir, quiet = TRUE,
                            envir = new.env())
  doc <- xml2::read_html(html)
  xml2::xml_remove(xml2::xml_find_all(doc, "//pre | //script | //style | //div[@id='refs']"))
  body <- xml2::xml_find_first(doc, "//body")
  txt <- xml2::xml_text(xml2::xml_find_all(body, ".//p[not(ancestor::li)] | .//li | .//td | .//th | .//caption | .//h1 | .//h2 | .//h3"))
  writeLines(txt, file.path(dir, paste0(a, "_text.txt")))
  words <- sum(lengths(regmatches(txt, gregexpr("[^[:space:]]+", txt))))
  out <- rbind(out, data.frame(label = label, article = a, words = words,
                               source_lines = length(readLines(file.path(dir, paste0(a, ".Rmd"))))))
}
print(out, row.names = FALSE)
