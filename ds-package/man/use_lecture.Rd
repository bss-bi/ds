\name{use_lecture}
\alias{use_lecture}
\title{Create a Quarto Lecture File}
\usage{
use_lecture(lecture, path = ".")
}
\arguments{
  \item{lecture}{A single positive whole number identifying a bundled lecture.}
  \item{path}{An existing directory in which to create the file. Defaults to the current working directory.}
}
\description{
Copies a bundled Quarto lecture template, with exercise questions and space for answers, into your project.
}
\details{
The file is named \file{l1.qmd} for lecture 1, for example. Existing files are
never overwritten. Update the course package from GitHub to obtain new or revised
templates. Only lecture 1 is currently bundled.
}
\value{The absolute path of the copied file, invisibly.}
\examples{
lecture_dir <- tempfile("lecture-")
dir.create(lecture_dir)
use_lecture(1, path = lecture_dir)
unlink(lecture_dir, recursive = TRUE)
}
