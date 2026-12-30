## Submission

This is a new submission.

## Test environments

* local: macOS, R 4.6.1
* win-builder: R-devel and R-release

## R CMD check results

0 errors | 0 warnings | 1 note

* New submission.

## Notes

* Examples that download data from official sources only run in interactive sessions.
  The tests for them are skipped on CRAN.
* Downloads are only written to `tools::R_user_dir("londonR", "cache")`. Outdated files
  are removed automatically, and `london_cache_clear()` removes all of them.
* The included data are published under open licences. Their sources and licences are
  given in the help page of each dataset.
