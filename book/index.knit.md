# Welcome to Data Science {#sec-mod-intro .unnumbered}



This site contains the notes for the introductory Data Science course at [Aarhus BSS][BSS] for students in the [HA][ha-programme] and [BSc][bsc-programme] programmes. The notes contain teaching modules with exercises and are updated during the course. The date above shows when the notes were last updated. [Lecture slides][slides] are also available.

The purpose of the course is to provide students with a practical foundation in the data science process as applied to business problems. The course introduces the main stages of working with data, from defining goals and identifying relevant data sources to acquiring, organising, transforming, and exploring data, and communicating results to relevant stakeholders. Particular emphasis is placed on developing students' ability to use programming and data-handling tools to turn raw data into a form that supports analysis and decision making.

The course develops the technical and analytical competences required to work systematically with data across different business disciplines. It provides students with a foundation for courses with data-driven analysis, while strengthening their ability to connect business problems, data, and analytical solutions.

## Lectures and exercises

The curriculum is organized in lectures and exercises. Below you will find a list of the lectures and exercises. 

<div style="overflow: hidden;">
  <iframe
    height="450"
    style="border: 0; width: calc(100% + 10px); margin-left: -10px;"
    src="https://docs.google.com/spreadsheets/d/e/2PACX-1vS0dTPZkzQ0nzH5vD_Tut8Mez9km2jKBJOnI-H7h1La7ZHCCTw-LGAcg09jEqyHVKfJoZCo5pGl14Oo/pubhtml?gid=65583529&amp;single=true&amp;widget=false&amp;headers=false&amp;chrome=false">
  </iframe>
  <p>You may need to scroll to see all content</p>
</div>


## Acknowledgements {#sec-ack}

Some of the materials in these notes are taken from various places

* The bookdown skeleton and some notes are based on the [TFA][tfa] course.
* @sec-basics2-debug is a revision of [Chapter 12](https://rstats.wtf/debugging-r) in @wtf.
* Some parts in Module @sec-mod-intro are inspired by [Chapter 1](https://r4ds.had.co.nz/introduction.html) in @r4ds. 
* @sec-basics1-console is using some text and images from [Chapter 1](https://moderndive.netlify.app/1-getting-started.html) in @moderndrive and [Chapter 2](https://stat545.com/block002_hello-r-workspace-wd-project.html) in @stat545.

<!-- * Exercise @sec-ex-gapminder1 is a revision of Chapters 6-7 in @stat545. -->
<!-- * Exercise @sec-ex-babynames1 is a revision of [Session 3](https://github.com/rstudio-education/welcome-to-the-tidyverse/blob/master/03-Transform/03-Transform-Exercises.Rmd) in the [Welcome to the tidyverse][course-welcome-to-the-tidyverse] course. -->
<!-- * Exercise @sec-ex-gapminder2 is a revision of [Chapter 9](https://rafalab.github.io/dsbook/gapminder.html) in @dsbook. -->
<!-- * Exercise @sec-ex-covid19 is inspired by the COVID19 application [exercise](https://raw.githubusercontent.com/rstudio-education/datascience-box/master/course-materials/application-exercises/ae-01b-covid/covid.Rmd) at the [data science in a box](https://github.com/rstudio-education/datascience-box) course. -->
<!-- * Exercise @sec-ex-lego is inspired by the Lego homework [exercise](https://github.com/rstudio-education/datascience-box/blob/master/course-materials/hw-instructions/hw-04/hw-04-legos-instructors.Rmd) at the [data science in a box](https://github.com/rstudio-education/datascience-box) course. -->
<!-- * Exercise @sec-ex-fish is inspired by the Fisheries application [exercise](https://github.com/rstudio-education/datascience-box/blob/master/course-materials/application-exercises/ae-05-fisheries-datajoins/fisheries.Rmd) at the [data science in a box](https://github.com/rstudio-education/datascience-box) course. -->

I would like to thank all for their inspiration.

This work is licensed under the Creative Commons Attribution-NonCommercial-ShareAlike 4.0 International [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/).


## How to cite

You can cite these notes using @ds (follow the link to see how it is cited).


[BSS]: https://bss.au.dk/en/
[ha-programme]: https://bachelor.au.dk/erhvervsoekonomi-ha
[bsc-programme]: https://bachelor.au.dk/en/economics-and-business-administration/

[course-notes]: https://bss-bi.github.io/ds/
[course-help]: https://github.com/bss-osca/tfa/issues
[cran]: https://cloud.r-project.org
[cheatsheet-readr]: https://rawgit.com/rstudio/cheatsheets/master/data-import.pdf
[course-welcome-to-the-tidyverse]: https://github.com/rstudio-education/welcome-to-the-tidyverse

[DataCamp]: https://www.datacamp.com/
[datacamp-signup]: https://www.datacamp.com/groups/shared_links/9525b5f91a45be9736178c6cc0c2fcf7860e8bc7743159c561ea6bbe5fd6d60f
[datacamp-r-intro]: https://learn.datacamp.com/courses/free-introduction-to-r
[datacamp-r-rmarkdown]: https://campus.datacamp.com/courses/reporting-with-rmarkdown
[datacamp-r-communicating]: https://learn.datacamp.com/courses/communicating-with-data-in-the-tidyverse
[datacamp-r-communicating-chap3]: https://campus.datacamp.com/courses/communicating-with-data-in-the-tidyverse/introduction-to-rmarkdown
[datacamp-r-communicating-chap4]: https://campus.datacamp.com/courses/communicating-with-data-in-the-tidyverse/customizing-your-rmarkdown-report
[datacamp-r-intermediate]: https://learn.datacamp.com/courses/intermediate-r
[datacamp-r-intermediate-chap1]: https://campus.datacamp.com/courses/intermediate-r/chapter-1-conditionals-and-control-flow
[datacamp-r-intermediate-chap2]: https://campus.datacamp.com/courses/intermediate-r/chapter-2-loops
[datacamp-r-intermediate-chap3]: https://campus.datacamp.com/courses/intermediate-r/chapter-3-functions
[datacamp-r-intermediate-chap4]: https://campus.datacamp.com/courses/intermediate-r/chapter-4-the-apply-family
[datacamp-r-functions]: https://www.datacamp.com/courses/introduction-to-writing-functions-in-r
[datacamp-r-tidyverse]: https://learn.datacamp.com/courses/introduction-to-the-tidyverse
[datacamp-r-strings]: https://learn.datacamp.com/courses/string-manipulation-with-stringr-in-r
[datacamp-r-dplyr]: https://learn.datacamp.com/courses/data-manipulation-with-dplyr
[datacamp-r-dplyr-bakeoff]: https://learn.datacamp.com/courses/working-with-data-in-the-tidyverse
[datacamp-r-ggplot2-intro]: https://learn.datacamp.com/courses/introduction-to-data-visualization-with-ggplot2
[datacamp-r-ggplot2-intermediate]: https://learn.datacamp.com/courses/intermediate-data-visualization-with-ggplot2
[dplyr-cran]: https://CRAN.R-project.org/package=dplyr
[debug-in-r]: https://rstats.wtf/debugging-r-code.html


[google-form]: https://forms.gle/s39GeDGV9AzAXUo18
[GitHub]: https://github.com/
[git-install]: https://git-scm.com/downloads
[github-actions]: https://github.com/features/actions
[github-pages]: https://pages.github.com/

[happy-git]: https://happygitwithr.com
[hg-install-git]: https://happygitwithr.com/install-git.html
[hg-why]: https://happygitwithr.com/big-picture.html#big-picture
[hg-github-reg]: https://happygitwithr.com/github-acct.html#github-acct
[hg-git-install]: https://happygitwithr.com/install-git.html#install-git
[hg-exist-github-first]: https://happygitwithr.com/existing-github-first.html
[hg-exist-github-last]: https://happygitwithr.com/existing-github-last.html
[hg-credential-helper]: https://happygitwithr.com/credential-caching.html
[hypothes.is]: https://web.hypothes.is/

[osca-programme]: https://masters.au.dk/operationsandsupplychainanalytics

[Peergrade]: https://peergrade.io
[peergrade-signup]: https://app.peergrade.io/join
[pkg-bookdown]: https://bookdown.org/yihui/bookdown/
[pkg-openxlsx]: https://ycphs.github.io/openxlsx/index.html
[pkg-ropensci-writexl]: https://docs.ropensci.org/writexl/
[pkg-jsonlite]: https://cran.r-project.org/web/packages/jsonlite/index.html

[R]: https://www.r-project.org
[RStudio]: https://rstudio.com
[posit-cloud]: https://posit.cloud/spaces/426101/join?access_code=GVlexpHQRCXUAiqRiC9ux_KgoAXUyilsrVtxjaB8
[r-cloud-mod7]: https://posit.cloud/spaces/426101/content/6689201
[r-cloud-mod8]: https://posit.cloud/spaces/426101/content/6689202
[r-cloud-mod9]: https://posit.cloud/spaces/426101/content/6689203
[r-cloud-mod10]: https://posit.cloud/spaces/426101/content/6689204
[r-cloud-mod11]: https://posit.cloud/spaces/426101/content/6689205
[r-cloud-mod12]: https://posit.cloud/spaces/426101/content/6689206
[r-cloud-mod13]: https://posit.cloud/spaces/426101/content/6689207
[r-cloud-mod14]: https://posit.cloud/spaces/426101/content/6689208
[r-cloud-mod15]: https://posit.cloud/spaces/426101/content/6689209
[rstudio-download]: https://rstudio.com/products/rstudio/download/#download
[rstudio-customizing]: https://support.rstudio.com/hc/en-us/articles/200549016-Customizing-RStudio
[rstudio-key-shortcuts]: https://support.rstudio.com/hc/en-us/articles/200711853-Keyboard-Shortcuts
[rstudio-workbench]: https://www.rstudio.com/wp-content/uploads/2014/04/rstudio-workbench.png
[r-markdown]: https://rmarkdown.rstudio.com/
[ropensci-writexl]: https://docs.ropensci.org/writexl/

[r4ds-intro]: https://r4ds.hadley.nz/intro.html
[r4ds-intro-video]: https://youtu.be/avN18_Icgi0?si=9vgMWV3uhTTObDaG
[r4ds-workflow]: https://r4ds.hadley.nz/workflow-basics.html
[r4ds-base-r]: https://r4ds.hadley.nz/base-R.html

[r4ds-pipes]: https://r4ds.had.co.nz/pipes.html
[r4ds-factors]: https://r4ds.had.co.nz/factors.html
[r4ds-strings]: https://r4ds.had.co.nz/strings.html
[r4ds-iteration]: https://r4ds.had.co.nz/iteration.html

[stat-545]: https://stat545.com
[stat-545-functions-part1]: https://stat545.com/functions-part1.html
[stat-545-functions-part2]: https://stat545.com/functions-part2.html
[stat-545-functions-part3]: https://stat545.com/functions-part3.html
[slides]: slides/index.html
[slides-welcome]: https://bss-osca.github.io/tfa/slides/00-tfa_welcome.html
[slides-m1-3]: https://bss-osca.github.io/tfa/slides/01-welcome_r_part.html
[slides-m4-5]: https://bss-osca.github.io/tfa/slides/02-programming.html
[slides-m6-8]: https://bss-osca.github.io/tfa/slides/03-transform.html
[slides-m9]: https://bss-osca.github.io/tfa/slides/04-plot.html
[slides-m83]: https://bss-osca.github.io/tfa/slides/05-joins.html

[tfa]: https://bss-osca.github.io/tfa/
[tidyverse-main-page]: https://www.tidyverse.org
[tidyverse-packages]: https://www.tidyverse.org/packages/
[tidyverse-core]: https://www.tidyverse.org/packages/#core-tidyverse
[tidyverse-ggplot2]: https://ggplot2.tidyverse.org/
[tidyverse-dplyr]: https://dplyr.tidyverse.org/
[tidyverse-tidyr]: https://tidyr.tidyverse.org/
[tidyverse-readr]: https://readr.tidyverse.org/
[tidyverse-purrr]: https://purrr.tidyverse.org/
[tidyverse-tibble]: https://tibble.tidyverse.org/
[tidyverse-stringr]: https://stringr.tidyverse.org/
[tidyverse-forcats]: https://forcats.tidyverse.org/
[tidyverse-readxl]: https://readxl.tidyverse.org
[tutorial-markdown]: https://commonmark.org/help/tutorial/


[video-install]: https://vimeo.com/415501284
[video-rstudio-intro]: https://vimeo.com/416391353
[video-packages]: https://vimeo.com/416743698
[video-projects]: https://vimeo.com/319318233
[video-r-intro-p1]: https://www.youtube.com/watch?v=vGY5i_J2c-c
[video-r-intro-p2]: https://www.youtube.com/watch?v=w8_XdYI3reU
[video-r-intro-p3]: https://www.youtube.com/watch?v=NuY6jY4qE7I
[video-subsetting]: https://www.youtube.com/watch?v=hWbgqzsQJF0&list=PLjTlxb-wKvXPqyY3FZDO8GqIaWuEDy-Od&index=10&t=0s
[video-datatypes]: https://www.youtube.com/watch?v=5AQM-yUX9zg&list=PLjTlxb-wKvXPqyY3FZDO8GqIaWuEDy-Od&index=10
[video-control-structures]: https://www.youtube.com/watch?v=s_h9ruNwI_0
[video-conditional-loops]: https://www.youtube.com/watch?v=2evtsnPaoDg
[video-functions]: https://www.youtube.com/watch?v=ffPeac3BigM
[video-tibble-vs-df]: https://www.youtube.com/watch?v=EBk6PnvE1R4
[video-dplyr]: https://www.youtube.com/watch?v=aywFompr1F4

[wiki-snake-case]: https://en.wikipedia.org/wiki/Snake_case
[wiki-camel-case]: https://en.wikipedia.org/wiki/Camel_case
[wiki-interpreted]: https://en.wikipedia.org/wiki/Interpreted_language
[wiki-literate-programming]: https://en.wikipedia.org/wiki/Literate_programming
[wiki-csv]: https://en.wikipedia.org/wiki/Comma-separated_values
[wiki-json]: https://en.wikipedia.org/wiki/JSON

[quarto-intro]: https://r4ds.hadley.nz/quarto.html


