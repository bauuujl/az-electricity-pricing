# =====================================================================
# convert_excel_to_csv.R
# Converts the EIA Excel files to CSV WITHOUT cleaning anything.
#
# Why not just "Save As CSV" in Excel?
#   Excel saves numbers as they are DISPLAYED. These files format numbers
#   with thousands separators ("1,285,839"), and the state file shows revenue
#   rounded to whole numbers, so Excel's CSV would add commas and drop
#   decimals. Reading every cell as text in R keeps the original values.
#
# What you will still see in the CSVs (that's your cleaning job in SQL):
#   - the 3 header rows at the top and the footnote row at the bottom
#   - "." placeholders and long float text such as 5415.3680000000004
#
# How to run (RStudio):
#   1. install.packages("readxl")          # once
#   2. Session > Set Working Directory > Choose Directory... and pick the
#      folder that holds the downloaded .xlsx files
#   3. Source this script (Ctrl+Shift+S). CSVs appear in a "csv" subfolder.
# =====================================================================
library(readxl)

dir.create("csv", showWarnings = FALSE)

save_raw_csv <- function(xlsx, sheet, out_name) {
  x <- suppressMessages(
    read_excel(xlsx, sheet = sheet, col_names = FALSE, col_types = "text")
  )
  write.table(x, file.path("csv", out_name), sep = ",", row.names = FALSE,
              col.names = FALSE, na = "", qmethod = "double")
  cat(sprintf("%-32s -> csv/%s (%d rows)\n", xlsx, out_name, nrow(x)))
}

# Utility-level monthly files (note: the 2020 file has a different name)
utility_files <- c("retail_sales_2020.xlsx", sprintf("sales_ult_cust_%d.xlsx", 2021:2026))
for (f in utility_files) save_raw_csv(f, 1, sub("\\.xlsx$", ".csv", f))

# State-level monthly file: only the "Monthly-States" sheet is needed
save_raw_csv("sales_revenue.xlsx", "Monthly-States", "sales_revenue_monthly_states.csv")
