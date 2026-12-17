# Semiparametric Regression of Big Data in R
## Nathaniel E. Helwig  
## Department of Statistics, University of Illinois  
## CSE Big Data Workshop:  May 29, 2014


# Outline of Talk
## 1) Introduction to R
##    * Downloading R 
##    * Basic calculations 
##    * Using R functions 
##    * Object classes in R
## 2) High Performance Computing 
##    * Limitations of R
##    * Optimized BLAS 
##    * Parallel computing 
##    * Big data issues
## 3) Flights Example
##    * Reading data into R 
##    * Parametric analysis 
##    * Nonparametric analysis 
##    * Semiparametric analysis
## 4) Miscellaneous
##    * El Niño example
##    * EEG example 
##    * Twitter example 
##    * Future work


# R = Free and Open-Source Statistics

## R is a free and open-source software environment for statistics. 
## * Created by Ross Ihaka and Robert Gentleman (at the University of Auckland, New Zealand)
## * Based on S language created by John Chambers (at Bell Labs)
## * Currently managed by The R Project for Statistical Computing
##   http://www.r-project.org/
## You can freely download R for various operating systems:
## * Mac 
## * Windows 
## * Linux


# RStudio IDE

## RStudio IDE is a free and open-source integrated development environment (IDE) for R.
## * Basic R interface is a bit rough (particularly on Windows) 
## * RStudio offers a nice environment through which you can use R 
## * Freely available at http://www.rstudio.com/
## You can freely download RStudio IDE for various operating systems:
## * Mac 
## * Windows 
## * Linux


# Storing and Manipulating Values in R

## Define objects x and y with values of 3 and 2, respectively: 
x <- 3
y <- 2

## Some calculations with the defined objects x and y:
x + y
x - y
x*y
x/y
x^y
x == y
## Warning: R is case sensitve, so x and X are not the same object.


# Some Basic R Functions

## Define objects x and y:
x <- c(1, 3, 4, 6, 8)
y <- c(2, 3, 5, 7, 9)

## Calculate the correlation:
cor(x, y)

## Calculate the covariance:
cov(x, y)

## Combine as columns
cbind(x,y)

## Combine as rows
rbind(x,y)


# Object-Oriented Style Programming

## R is an object-oriented language, where an “object” is a general term.
## Any R object X has an associated “class”, which indicates the type of object that X represents.
## * S3 classes: simple naming convention used by most R packages 
## * S4 classes: more advanced (true) object-oriented class system
## Overall idea of object-oriented style programming:
## * Some R functions are only defined for a particular class of input X
## * Other R functions perform different operations depending on the class of the input object X.


# Some Basic R Classes

## numeric class: 
x <- c(1, 3, -2)
x
class(x)

## integer class:
x <- c(1L, 3L, -2L)
x
class(x)

## character class:
x <- c("a", "a", "b")
x
class(x)

## factor class:
x <- factor(c("a", "a", "b"))
x
class(x)

# Some More R Classes

## matrix class:
x <- c(1, 3, -2)
y <- c(2, 0, 7)
z <- cbind(x, y)
z
class(z)

## data.frame class:
x <- c(1, 3, -2)
y <- c("a", "a", "b")
z <- data.frame(x,y)
z
class(z)


# Two Major Limitations of R

## R is great for statistics and data visualization, but...
## 1. R is NOT optimized for parallel computing 
##    * Default build uses single-threaded BLAS 
##    * Default build has no parallel computing ability
## 2. R reads all data into virtual memory
##    * Default build can NOT read data from file on demand 
##    * Need to buy more RAM??


# Linking R to Faster BLAS

## R’s standard BLAS library is very stable, but single-threaded.
## Can link R to optimized BLAS. Popular choices include:
## * OpenBLAS: http://www.openblas.net/
## * ATLAS: http://math-atlas.sourceforge.net/
## * MKL: https://software.intel.com/en-us/intel-mkl
## For your particular OS and BLAS combination, instructions to link to R can (typically) be found on someone’s blog... Google it
## * OpenBLAS is simple to link to R on Unbuntu (I’ve heard)


# Linking R to Faster BLAS in Mac OS

## Mac OS comes with vecLib BLAS, which are simple to link to R. 
## * Supported by Apple’s Accelerate Framework
## In R 2.15 and before, input the following into Terminal:
##   cd /Library/Frameworks/R.framework/Resources/lib
##   ln -sf libRblas.vecLib.dylib libRblas.dylib
## ￼In R 3.0 and above, libRblas.vecLib.dylib is not included with the R download, but you can still link to vecLib by replacing libRblas.vecLib.dylib with
##   /System/Library/Frameworks/Accelerate.framework/Frameworks/vecLib.framework/Versions/Current/libBLAS.dylib


# Linking R to Faster BLAS in Mac OS (example)

## Example on MacBook Pro (2.53 GHz Intel Core 2 Duo, 4GB RAM):
### with R’s standard BLAS
set.seed(123)
x <- matrix(rnorm(10^6), 10^4, 100)
system.time({svd(x)})
### with Apple’s vecLib BLAS
set.seed(123)
x <- matrix(rnorm(10^6), 10^4, 100)
system.time({svd(x)})


# Parallel/Multicore Computing Packages

## R has many add-on packages for parallel computing:
## * multicore: basic multicore/parallel processing
## * Rmpi: interface (wrapper) to message-passing interface snow: Simple Network Of Workstations
## * snowfall: interface (wrapper) to snow
## * Note that there are several others too (see link below)

http://cran.r-project.org/web/views/HighPerformanceComputing.html


# Parallel Package Comparisons

## Helpful table from Schmidberger et al. (2009):


# R != Big Data Software

## R is NOT a big data software
## * R holds all objects in virtual memory
## * R has implicit memory limits
## * Maximum array dimension: 231 − 1 ≈ 2 × 109
## Address space memory limits (for all objects) are system-specific
## * Windows
##   - 32-bit: 2Gb OS-imposed limit - 64-bit: 8Tb OS-imposed limit
## * Unix
##   - 32-bit: 4Gb OS-imposed limit
##   - 64-bit: “essentially infinite” (e.g., 128Tb for Linux on x86_64 cpus)


# Some Notes on bigmemory Package

## The **bigmemory** package features the big.matrix object class. 
## * Points to data structure in C++
## * **big.matrix** objects are *call by reference*, so need special analysis functions (typical R objects are call by value)
## * **biganalytics** and **bigtabulate** packages provide analysis functions for **big.matrix** objects

## Uses standard C++ data structures:
Type | Bytes | Aprox. Range
____ | _____ | ____________
double | 8 | 1.7E ± 308
integer | 4 |  ±2,147,483,647
short | 2 |  ±32,767 
char | 1 | ±127


# Airline On-Time Performance

## From Statistical Computing and Statistical Graphics 2009 Data Expo, *American Statistical Association*
http://stat-computing.org/dataexpo/2009/
  
  
## Full data set contains flight arrival/departure details for all US commercial flights from October 1987 to April 2008.
## * Have 29 variables about arrival/departure 
## * Have about 120 million records (flights) 
## * Data size: 12GB
## We will focus on data from 2003–2008 (approximately 4GB).

  
# Big Data Problems and Solutions

## Problem:  With 4GB of RAM, how can I even get the 4GB of data into R??
## Solution 1:  Preprocess the data outside of R, and input the (smaller) subset of data you want to analyze in R.
## Solution 2:  You could use the big.matrix function from bigmemory package (can read data from memory or file, so you can exceed RAM)


# Simple BASH Preprocessing (via awk)

## Shell script that finds all flights with non-missing data and 1–120 minute delays (and a valid departure time):
## #!/bin/bash
## # flights.sh #
## #
## # Created by Nathaniel E. Helwig on 5/20/14.
## # Copyright 2014 University of Illinois. All rights reserved.
## cd "/Users/Nate/Desktop/CSE_2014/Rcode/data/"
## pr *.csv | cut -d "," -f1,2,5,15,16 | \
##   awk -F, ’(!/Year/) && (!/NA/) && ($4 > 0) && ($4 <= 120) && ($5 > 0) && ($5 <= 120) \
##     { if(length($3)==3 && substr($3,2,2)<=59) { \ 
##         print $1","$2","substr($3,1,1)","$4","$5 \
##     } else if(length($3)==4 && substr($3,1,2)<=24 && substr($3,3,2)<=59) { \ 
##         print $1","$2","substr($3,1,2)","$4","$5 \
##     }\
##     }’ > flights.csv
## wc -l flights.csv
## Saves **Year**, **Month**, **DepHour**, **DepDelay**, and **ArrDelay** in file **flights.csv**; then prints number of lines in **flights.csv**


# Reading Flights Data into R (first time)

## First we need to open R and load the big packages:

### load big packages and data

###  library function loads package
library(bigmemory)      # ver 4.4.6
library(biganalytics)   # ver 1.1.1
library(biglm)          # ver 0.9-1
library(bigsplines)     # ver 1.0-1

## First time you read-in data use read.big.matrix function:

### load data as class "big.matrix" with "short" data structure
mypath <- "/Users/rebeccastevens/"
flights <- read.big.matrix(filename = paste(mypath, "flights.csv", sep = ""),
                           col.names = c("Year", "Month", "DepHour", "DepDelay", "ArrDelay"),
                           type = "short",
                           backingfile = "flights.bin",
                           backingpath = mypath,
                           descriptorfile = "flights.desc")
## and create a **backingfile** and **descriptorfile** for later read-ins.

# Reading Flights Data into R (another time)

## Look at data we just read-in:

class(flights)
flights[1:4, ]

## When you reread-in the data, use attach.big.matrix function:
### can reload data using "attach.big.matrix" function:
library(bigmemory)
mypath <- "/Users/rebeccastevens/"
flights <- attach.big.matrix("flights.desc", 
                             backingfile = "flights.bin", 
                             backingpath = mypath)
flights[1:4, ]


# Some Descriptive Statistics

### look at descriptive statistics
### print data dimensions and column names
dim(flights)
colnames(flights)

### look at variable ranges
apply(flights, 2, range)

### look at variable means
apply(flights, 2, mean)

### look at correlation between DepDelay and ArrDelay
cor(flights[ , 4], flights[ , 5])


# Simple Linear Regression (SLR) Model


# SLR of Full Flights Data

## Predict ArrDelay from DepDelay:

### simple linear regression (biglm.big.matrix)
### fit big linear regression model (using big.matrix interface)
linmod <- biglm.big.matrix(ArrDelay ~ DepDelay, data = flights)
linsum <- summary(linmod)
linsum
linsum$rsq


# Plot Full SLR Results

## Plot regression line with 95% pointwise confidence interval:

### create prediction function
newdata <- data.frame(DepDelay = seq(1, 120, length = 200), 
                      ArrDelay = rep(0, 200))
linpred <- predict(linmod, newdata, se.fit = TRUE, make.function = TRUE)
yhat <- linpred[[1]](newdata$DepDelay)
yhatse <- sqrt(diag(linpred[[2]](newdata$DepDelay)))

# plot regression line with pointwise confidence intervals
plot(newdata$DepDelay, yhat, type = "l",
     xlab = "Departure Delay (min)",
     ylab = "Exp. Arrival Delay (min)")
lines(newdata$DepDelay, yhat + 2*yhatse, lty = 2, col = "red")
lines(newdata$DepDelay, yhat - 2*yhatse, lty = 2, col = "red")


# SLR of Random Subset of Flights Data

## Predict **ArrDelay** from **DepDelay** using 10^6 observations:

### simple linear regression (biglm)

### get subset of data
set.seed(123)
subidx <- sample.int(nrow(flights), 10^6)
flightsub <- as.data.frame(flights[subidx, ])

### fit big linear regression model (using biglm)
linmods <- biglm(ArrDelay ~ DepDelay, data = flightsub)
linsums <- summary(linmods)
# compare solutions
linsum
linsums


# Multiple Linear Regression (MLR) Model


# MLR of Full Flights Data

## Predict **ArrDelay** from **Year**, **Month**, **DepHour**, and **DepDelay**:

# create prediction function
linpred <- predict(linmods, newdata, se.fit = TRUE, make.function = TRUE)
yhat <- linpred[[1]](newdata$DepDelay)
yhatse <- sqrt(diag(linpred[[2]](newdata$DepDelay)))

# plot regression line with pointwise confidence intervals
plot(newdata$DepDelay, yhat, type = "l",
     xlab = "Departure Delay (min)",
     ylab = "Exp. Arrival Delay (min)")
lines(newdata$DepDelay, yhat + 2*yhatse, lty = 2, col = "red")
lines(newdata$DepDelay, yhat - 2*yhatse, lty = 2, col = "red")

# multiple linear regression (biglm.big.matrix)

# fit big linear regression model (using big.matrix interface)
mlrmod <- biglm.big.matrix(ArrDelay ~ Year + Month + DepHour + DepDelay, 
                           data = flights)
mlrsum <- summary(mlrmod)
mlrsum
mlrsum$rsq


#Plot Full MLR Results

## Plot regression lines (with 95% CIs) at average covariate values:


## R Code for Full MLR Plot
# create prediction function
newdata <- data.frame(Year = seq(2003, 2008, length = 200),
                      Month = seq(1, 12, length = 200),
                      DepHour = seq(1, 24, length = 200),
                      DepDelay = seq(1, 120, length = 200),
                      ArrDelay = rep(0, 200))
mlrpred <- predict(mlrmod, newdata, se.fit = TRUE, make.function = TRUE)

# set up plot
mfs <- apply(flights, 2, mean)
par(mfrow = c(2, 2))

# plot line and 95% pointwise CI for Year
yhat <- mlrpred[[1]](cbind(newdata[, 1], mfs[2], mfs[3], mfs[4]))
yhatse <- sqrt(diag(mlrpred[[2]](cbind(newdata[,1], mfs[2], mfs[3], mfs[4]))))
plot(newdata$Year, yhat, type = "l",
     xlab = "Departure Year",
     ylab = "Exp. Arrival Delay (min)")
lines(newdata$Year, yhat + 2*yhatse, lty = 2, col = "red")
lines(newdata$Year, yhat - 2*yhatse, lty = 2, col = "red")

# plot line and 95% pointwise CI for Month
yhat <- mlrpred[[1]](cbind(mfs[1],newdata[,2],mfs[3],mfs[4]))
yhatse <- sqrt(diag(mlrpred[[2]](cbind(mfs[1], newdata[,2], mfs[3], mfs[4]))))
plot(newdata$Month, yhat, type = "l",
     xlab = "Departure Month",
     ylab = "Exp. Arrival Delay (min)")
lines(newdata$Month,yhat + 2*yhatse, lty = 2, col = "red")
lines(newdata$Month,yhat - 2*yhatse, lty = 2, col = "red")

# plot line and 95% pointwise CI for DepHour
yhat <- mlrpred[[1]](cbind(mfs[1], mfs[2], newdata[,3], mfs[4]))
yhatse <- sqrt(diag(mlrpred[[2]](cbind(mfs[1], mfs[2], newdata[,3], mfs[4]))))
plot(newdata$DepHour, yhat, type = "l",
     xlab = "Departure Time (24 hr)",
     ylab = "Exp. Arrival Delay (min)")
lines(newdata$DepHour, yhat + 2*yhatse, lty = 2, col = "red")
lines(newdata$DepHour, yhat - 2*yhatse, lty = 2, col = "red")

# plot line and 95% pointwise CI for DepDelay
yhat <- mlrpred[[1]](cbind(mfs[1], mfs[2], mfs[3], newdata[,4]))
yhatse <- sqrt(diag(mlrpred[[2]](cbind(mfs[1], mfs[2], mfs[3], newdata[,4]))))
plot(newdata$DepDelay, yhat, type = "l",
     xlab = "Departure Delay (min)",
     ylab = "Exp. Arrival Delay (min)")
lines(newdata$DepDelay, yhat + 2*yhatse, lty = 2, col = "red")
lines(newdata$DepDelay, yhat - 2*yhatse, lty = 2, col = "red")


# MLR of Random Subset of Flights Data

## Predict ArrDelay from other variables using 106 observations:

### multiple linear regression (biglm)
### fit big linear regression model (using biglm)
mlrmods <- biglm(ArrDelay ~ Year + Month + DepHour + DepDelay, data = flightsub)
mlrsums <- summary(mlrmods)
### compare solutions
mlrsum
mlrsums


# Nonparametric Regression (NPR) Model


# Smoothing Spline Approach to NPR


# Smoothing Spline Estimation


# Some Notes on **bigsplines** Package

## Currently, four primary functions in **bigsplines** package:
## * **bigspline**: Unidimensional cubic smoothing splines
##  - Unconstrained or periodic 
## * **bigtps**: Cubic thin-plate splines
- Supports 1-, 2-, or 3-dimensional predictors
bigssa: Smoothing Spline Anova (tensor product splines)
- Supports cubic, cubic periodic, thin-plate, and nominal splines
bigssp: Smoothing Splines with Parametric effects
- More general than bigssa; supports parametric predictors too



# create prediction function
newdata <- data.frame(Year = seq(2003, 2008, length = 200),
                      Month = seq(1, 12, length = 200),
                      DepHour = seq(1, 24, length = 200),
                      DepDelay = seq(1, 120, length = 200),
                      ArrDelay = rep(0, 200))
mlrpred <- predict(mlrmods, newdata, se.fit = TRUE, make.function = TRUE)

# set up plot
mfs = apply(flightsub, 2, mean)
par(mfrow = c(2, 2))

# plot line and 95% pointwise CI for Year
yhat <- mlrpred[[1]](cbind(newdata[,1], mfs[2], mfs[3], mfs[4]))
yhatse <- sqrt(diag(mlrpred[[2]](cbind(newdata[,1], mfs[2], mfs[3], mfs[4]))))
plot(newdata$Year, yhat, type = "l",
     xlab = "Departure Year",
     ylab = "Exp. Arrival Delay (min)")
lines(newdata$Year, yhat + 2*yhatse, lty = 2, col = "red")
lines(newdata$Year, yhat - 2*yhatse, lty = 2, col = "red")

# plot line and 95% pointwise CI for Month
yhat <- mlrpred[[1]](cbind(mfs[1], newdata[,2], mfs[3], mfs[4]))
yhatse <- sqrt(diag(mlrpred[[2]](cbind(mfs[1], newdata[,2], mfs[3], mfs[4]))))
plot(newdata$Month, yhat, type = "l", ylim = c(27.2, 27.6),
     xlab = "Departure Month",
     ylab = "Exp. Arrival Delay (min)")
lines(newdata$Month, yhat + 2*yhatse, lty = 2, col = "red")
lines(newdata$Month, yhat - 2*yhatse, lty = 2, col = "red")

# plot line and 95% pointwise CI for DepHour
yhat <- mlrpred[[1]](cbind(mfs[1], mfs[2], newdata[,3], mfs[4]))
yhatse <- sqrt(diag(mlrpred[[2]](cbind(mfs[1], mfs[2], newdata[,3], mfs[4]))))
plot(newdata$DepHour, yhat, type = "l",
     xlab = "Departure Time (24 hr)",
     ylab = "Exp. Arrival Delay (min)")
lines(newdata$DepHour, yhat + 2*yhatse, lty = 2, col = "red")
lines(newdata$DepHour, yhat - 2*yhatse, lty = 2, col = "red")

# plot line and 95% pointwise CI for DepDelay
yhat <- mlrpred[[1]](cbind(mfs[1], mfs[2], mfs[3], newdata[,4]))
yhatse <- sqrt(diag(mlrpred[[2]](cbind(mfs[1], mfs[2], mfs[3], newdata[,4]))))
plot(newdata$DepDelay, yhat, type = "l",
     xlab = "Departure Delay (min)",
     ylab = "Exp. Arrival Delay (min)")
lines(newdata$DepDelay, yhat + 2*yhatse, lty = 2, col = "red")
lines(newdata$DepDelay, yhat - 2*yhatse, lty = 2, col = "red")

# nonparametric regression (full data)

# set up plot
par(mfrow = c(2, 2))

# Year vs. ArrDelay using cubic spline with 4 knots
smod <- bigspline(flights[,1], flights[,5], nknots = 4)
newdata <- data.frame(Year = seq(2003, 2008, length = 50))
spred <- predict(smod, newdata, se.fit = TRUE)
yhat <- spred[[1]]
yhatse <- spred[[2]]
plot(newdata$Year, yhat, type = "l",
     xlab = "Departure Year",
     ylab = "Exp. Arrival Delay (min)",
     main = bquote(R^2==.(round(smod$info[2],4))))
lines(newdata$Year, yhat + 2*yhatse, lty = 2, col = "red")
lines(newdata$Year, yhat - 2*yhatse, lty = 2, col = "red")

# Month vs. ArrDelay using periodic cubic spline with 6 knots
smod <- bigspline(flights[,2], flights[,5], type = "per", nknots = 6)
newdata <- data.frame(Month = seq(1, 12, length = 200))
spred <- predict(smod, newdata, se.fit = TRUE)
yhat <- spred[[1]]
yhatse <- spred[[2]]
plot(newdata$Month, yhat, type = "l", 
     xlab = "Departure Month",
     ylab = "Exp. Arrival Delay (min)",
     main = bquote(R^2==.(round(smod$info[2],4))))
lines(newdata$Month, yhat + 2*yhatse, lty = 2, col = "red")
lines(newdata$Month, yhat - 2*yhatse,lty = 2,col = "red")

# DepHour vs. ArrDelay using periodic cubic spline with 12 knots
smod <- bigspline(flights[,3], flights[,5], type = "per", nknots = 12)
newdata <- data.frame(DepHour = seq(1, 24, length = 200))
spred <- predict(smod, newdata, se.fit = TRUE)
yhat <- spred[[1]]
yhatse <- spred[[2]]
plot(newdata$DepHour, yhat, type = "l",
     xlab = "Departure Time (24 hr)",
     ylab = "Exp. Arrival Delay (min)",
     main = bquote(R^2==.(round(smod$info[2],4))))
lines(newdata$DepHour, yhat + 2*yhatse, lty = 2, col = "red")
lines(newdata$DepHour, yhat - 2*yhatse, lty = 2, col = "red")

# DepDelay vs. ArrDelay using cubic spline with 10 knots
smod <- bigspline(flights[,4], flights[,5], type = "cub", nknots = 10)
newdata <- data.frame(DepDelay = seq(1, 120, length = 200))
spred <- predict(smod, newdata, se.fit = TRUE)
yhat <- spred[[1]]
yhatse <- spred[[2]]
plot(newdata$DepDelay, yhat, type="l",
     xlab = "Departure Delay (min)",
     ylab = "Exp. Arrival Delay (min)",
     main = bquote(R^2==.(round(smod$info[2],4))))
lines(newdata$DepDelay, yhat + 2*yhatse, lty = 2, col = "red")
lines(newdata$DepDelay, yhat - 2*yhatse, lty = 2, col = "red")

# nonparametric regression (subset data)

# set up plot
par(mfrow = c(2, 2))

# Year vs. ArrDelay using cubic spline with 4 knots
smod <- bigspline(flightsub[,1], flightsub[,5], nknots = 4)
newdata <- data.frame(Year = seq(2003, 2008, length = 50))
spred <- predict(smod, newdata, se.fit=TRUE)
yhat <- spred[[1]]
yhatse <- spred[[2]]
plot(newdata$Year, yhat, type = "l",
     xlab = "Departure Year",
     ylab = "Exp. Arrival Delay (min)",
     main = bquote(R^2==.(round(smod$info[2],4))))
lines(newdata$Year, yhat + 2*yhatse, lty = 2, col = "red")
lines(newdata$Year, yhat - 2*yhatse, lty = 2, col = "red")
title(bquote(R^2==.(round(smod$info[2],4))))

# Month vs. ArrDelay using periodic cubic spline with 6 knots
smod <- bigspline(flightsub[,2], flightsub[,5], type = "per", nknots = 6)
newdata <- data.frame(Month = seq(1, 12, length = 200))
spred <- predict(smod, newdata, se.fit = TRUE)
yhat <- spred[[1]]
yhatse <- spred[[2]]
plot(newdata$Month, yhat, type = "l",
     xlab = "Departure Month",
     ylab = "Exp. Arrival Delay (min)",
     main = bquote(R^2==.(round(smod$info[2],4))))
lines(newdata$Month, yhat + 2*yhatse, lty = 2, col = "red")
lines(newdata$Month, yhat - 2*yhatse, lty = 2, col = "red")

# DepHour vs. ArrDelay using periodic cubic spline with 12 knots
smod <- bigspline(flightsub[,3], flightsub[,5], type = "per", nknots = 12)
newdata <- data.frame(DepHour=seq(1, 24, length = 200))
spred <- predict(smod, newdata, se.fit = TRUE)
yhat <- spred[[1]]
yhatse <- spred[[2]]
plot(newdata$DepHour, yhat, type = "l",
     xlab = "Departure Time (24 hr)",
     ylab = "Exp. Arrival Delay (min)", 
     main = bquote(R^2==.(round(smod$info[2],4))))
lines(newdata$DepHour, yhat + 2*yhatse, lty = 2, col = "red")
lines(newdata$DepHour, yhat - 2*yhatse, lty = 2, col = "red")

# DepDelay vs. ArrDelay using cubic spline with 10 knots
smod <- bigspline(flightsub[,4], flightsub[,5], type = "cub", nknots = 10)
newdata <- data.frame(DepDelay = seq(1, 120, length = 200))
spred <- predict(smod, newdata, se.fit = TRUE)
yhat <- spred[[1]]
yhatse <- spred[[2]]
plot(newdata$DepDelay, yhat, type = "l",
     xlab = "Departure Delay (min)",
     ylab = "Exp. Arrival Delay (min)",
     main = bquote(R^2==.(round(smod$info[2],4))))
lines(newdata$DepDelay, yhat + 2*yhatse, lty = 2, col = "red")
lines(newdata$DepDelay, yhat - 2*yhatse, lty = 2, col = "red")

#### semiparametric regression

#### fit semiparametric model
smod <- bigssp(ArrDelay ~ Year + Month + DepHour + DepDelay, data = flightsub,
               type = list(Year = "cub", Month = "per", DepHour = "per", DepDelay = "prm"),
               nknots = 30,
               rparm = list(Year = 0.01, Month = 0.01, DepHour = 0.01, DepDelay = 5),
               skip.iter = FALSE)
smod

### set up plot
par(mfrow = c(2, 2))

### plot line and 95% Bayesian CI for Year
newdata <- data.frame(Year = seq(2003, 2008, length = 50))
spred <- predict(smod, newdata, se.fit = TRUE, include = "Year")
yhat <- spred[[1]]
yhatse <- spred[[2]]
plot(newdata$Year, yhat, type="l", ylim=c(-0.8, 0.4),
     xlab = "Departure Year",
     ylab = "Exp. Arrival Delay (min)",
     main = "Year effect")
lines(newdata$Year, yhat + 2*yhatse, lty = 2, col = "red")
lines(newdata$Year, yhat - 2*yhatse, lty = 2, col = "red")

### plot line and 95% Bayesian CI for Month
newdata <- data.frame(Month = seq(1, 12, length = 50))
spred <- predict(smod, newdata, se.fit = TRUE, include = "Month")
yhat <- spred[[1]]
yhatse <- spred[[2]]
plot(newdata$Month, yhat, type = "l", ylim = c(-0.5, 0.5),
     xlab = "Departure Month",
     ylab = "Exp. Arrival Delay (min)",
     main = "Month effect")
lines(newdata$Month, yhat + 2*yhatse, lty = 2, col = "red")
lines(newdata$Month, yhat - 2*yhatse, lty = 2, col = "red")

### plot line and 95% Bayesian CI for DepHour
newdata <- data.frame(DepHour = seq(1, 24, length = 50))
spred <- predict(smod, newdata, se.fit = TRUE, include = "DepHour")
yhat <- spred[[1]]
yhatse <- spred[[2]]
plot(newdata$DepHour, yhat, type = "l",
     xlab = "Departure Time (24 hr)",
     ylab = "Exp. Arrival Delay (min)", main = "DepHour effect")
lines(newdata$DepHour, yhat + 2*yhatse, lty = 2, col = "red")
lines(newdata$DepHour, yhat - 2*yhatse, lty = 2, col = "red")

### plot line and 95% Bayesian CI for DepDelay
newdata <- data.frame(DepDelay = seq(1, 120, length = 50))
spred <- predict(smod, newdata, se.fit = TRUE, include = "DepDelay")
yhat <- spred[[1]]
yhatse <- spred[[2]]
plot(newdata$DepDelay, yhat, type = "l",
     xlab = "Departure Delay (min)",
     ylab = "Exp. Arrival Delay (min)",
     main = "DepDelay effect")
lines(newdata$DepDelay, yhat + 2*yhatse, lty = 2, col = "red")
lines(newdata$DepDelay, yhat - 2*yhatse, lty = 2, col = "red")

# R Code for Fitting NPR Model

## Cubic spline for Year, periodic cubic splines for Month and DepHour, and cubic spline for DepDelay.

### nonparametric regression (all predictors)

### fit nonparametric model
smod <- bigssp(ArrDelay ~ Year + Month + DepHour + DepDelay, 
               data = flightsub,
               type = list(Year = "cub", 
                           Month = "per", 
                           DepHour = "per", 
                           DepDelay = "cub"),
               nknots = 30,
               rparm = list(Year = 0.02, 
                            Month = 0.01, 
                            DepHour = 0.01, 
                            DepDelay = 0.02),
               skip.iter = FALSE)
smod

### set up plot
par(mfrow = c(2, 2))

### plot line and 95% Bayesian CI for Year
newdata <- data.frame(Year = seq(2003, 2008, length = 50))
spred <- predict(smod, newdata, se.fit = TRUE, include = "Year")
yhat <- spred[[1]]
yhatse <- spred[[2]]
plot(newdata$Year, yhat, type = "l", ylim = c(-0.8, 0.4),
     xlab = "Departure Year",
     ylab = "Exp. Arrival Delay (min)", 
     main = "Year effect")
lines(newdata$Year, yhat + 2*yhatse, lty = 2, col = "red")
lines(newdata$Year, yhat - 2*yhatse, lty = 2,col = "red")

### plot line and 95% Bayesian CI for Month
newdata <- data.frame(Month = seq(1, 12, length = 50))
spred <- predict(smod, newdata, se.fit = TRUE, include = "Month")
yhat <- spred[[1]]
yhatse <- spred[[2]]
plot(newdata$Month, yhat, type = "l", ylim = c(-0.5, 0.5),
     xlab = "Departure Month",
     ylab = "Exp. Arrival Delay (min)",
     main = "Month effect")
lines(newdata$Month, yhat + 2*yhatse, lty = 2, col = "red")
lines(newdata$Month, yhat - 2*yhatse, lty = 2, col = "red")

### plot line and 95% Bayesian CI for DepHour
newdata <- data.frame(DepHour = seq(1, 24, length = 50))
spred <- predict(smod, newdata, se.fit = TRUE, include = "DepHour")
yhat <- spred[[1]]
yhatse <- spred[[2]]
plot(newdata$DepHour, yhat, type = "l", 
     xlab = "Departure Time (24 hr)",
     ylab = "Exp. Arrival Delay (min)",
     main = "DepHour effect")
lines(newdata$DepHour, yhat + 2*yhatse, lty = 2, col = "red")
lines(newdata$DepHour, yhat - 2*yhatse, lty = 2, col = "red")

### plot line and 95% Bayesian CI for DepDelay
newdata <- data.frame(DepDelay = seq(1, 120, length = 50))
spred <- predict(smod, newdata, se.fit = TRUE, include = "DepDelay")
yhat <- spred[[1]]
yhatse <- spred[[2]]
plot(newdata$DepDelay, yhat, type = "l",
     xlab = "Departure Delay (min)",
     ylab = "Exp. Arrival Delay (min)",
     main = "DepDelay effect")
lines(newdata$DepDelay, yhat + 2*yhatse, lty = 2, col = "red")
lines(newdata$DepDelay, yhat - 2*yhatse, lty = 2, col = "red")

# Things to Come...

## Methodological plans for the bigsplines package include: 
## * bigssg: Smoothing Spline Generalized regression (extension of bigssp for non-Gaussian data) 
## * bigssd: Smoothing Spline Density estimation 
## * Significance testing for non/parametric effects 
## * Support for random effects

## Computational plans for the bigsplines package include: 
## * Further algorithm improvements (can be 10x faster) 
## * Support for parallel computation
## * Support for big.matrix objects

# Contact Information

## Summer contact:
## * Nathaniel E. Helwig, Visiting Assistant Professor 
## * Department of Statistics, University of Illinois at Urbana-Champaign 
## * Email: nhelwig2@illinois.edu

## Future contact:
## * Nathaniel E. Helwig, Assistant Professor
## * School of Statistics and Department of Psychology, University of Minnesota (Twin Cities) 
## * Email: helwig@umn.edu

# References

## Craven, P. and G. Wahba (1979). Smoothing noisy data with spline functions: Estimating the correct degree of smoothing by the method of generalized cross-validation. Numerische Mathematik 31, 377–403.

## Gu, C. (2013). Smoothing Spline ANOVA Models (Second ed.). New York: Springer-Verlag. Helwig, N. E. (2013, May). Fast and stable smoothing spline analysis of variance models for large samples with applications to electroencephalography data analysis. Ph.D. thesis, University of Illinois at Urbana-Champaign.

## Helwig, N. E. (in prep.). Nonparametric analysis of group differences in multivariate time series data: Application to electroencephalography data analysis.

## Helwig, N. E. and P. Ma (in prep.). Nonparametric Gaussian regression for ultra large samples:  Scalable computation via rounding parameters.

## Helwig, N. E. and P. Ma (in press). Fast and stable multiple smoothing parameter selection in smoothing spline analysis of variance models with large samples. Journal of Computational and Graphical Statistics.

## Helwig, N. E., P. Ma, and S. Wang (in prep.). Nonparametric analysis of spatiotemporal trends in social media data.

## Kim, Y.-J. and C. Gu (2004). Smoothing spline gaussian regression: More scalable computation via efficient approximation. Journal of the Royal Statistical Society, Series B 66, 337–356. 

## Schmidberger, M., M. Morgan, D. Eddelbuettel, H. Yu, L. Tierney, and U. Mansmann (2009). State of the art in parallel computing with R. Journal of Statistical Software 31, 1–27. 

## Wahba, G. (1990). Spline models for observational data. Philadelphia: Society for Industrial and Applied Mathematics.
