\name{use_exercise}
\alias{use_exercise}
\title{Create a Quarto Exercise File}
\usage{
use_exercise(file = "exercise.qmd")
}
\arguments{
  \item{file}{The destination filename or path, ending in \file{.qmd}.
  Its directory must already exist. Defaults to \file{exercise.qmd} in the
  current working directory.}
}
\description{
Copies the general Quarto exercise template into your project, with title and
author fields, package and data setup, and space for exercise questions and answers.
}
\details{
Existing files and directories are never overwritten. Choose a different filename
for each exercise. Open the file in RStudio, fill in the questions and answers,
and click Render to create an HTML document. Incomplete code chunks are initially
unevaluated; change their \code{eval} option to \code{true} when they are ready.
Update the course package from GitHub to obtain revised templates.
}
\value{The absolute path of the copied file, invisibly.}
\seealso{\code{\link{use_lecture}} for lecture-specific templates.}
\examples{
exercise_file <- tempfile("exercise-", fileext = ".qmd")
use_exercise(exercise_file)
unlink(exercise_file)
}
