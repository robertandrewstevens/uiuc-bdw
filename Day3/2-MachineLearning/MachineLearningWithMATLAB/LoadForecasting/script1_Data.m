%% Electricity Demand Forecasting - Access & Explore Data
% This script demonstrates visualizing the different variables in the load
% forecasting problem to build intuition for the right features to use as
% predictors in building a forecasting product. 

% Copyright 2014 The MathWorks, Inc.

%% Import Weather & Load Data
% The data set used is a table of historical hourly loads and temperature
% observations from the New England ISO for the years 2004 to 2013. The
% weather information includes the dry bulb temperature and the dew point.

load(['Data' filesep 'ISONECA_Table'])

%% Visualize Response Variable
% The quantity to be predicted is the SYSLoad variable in the table.
% Visualize it to get a feel for it's structure. Zoom and pan to explore
% the time series. Try to determine the following:
%
% * Is there a consistent periodic shape to the series? Does that shape
% change over time
% * Is there a longer term pattern? Weekly perhaps

plot(NEData.NumDate, NEData.SYSLoad);

Util.dynamicDateTicks;
grid on;
ylabel('System Load (Demand) in MW'); 

%% Identify Possible Predictors
% What are some of the factors that influence electricity demand that could
% be used in a model to predict it?

%%
% For example, what is the relationship between temperature and demand?

scatter(NEData.DryBulb, NEData.SYSLoad, 1)

%%
% That plot is overwhelmed by too many data points. How can we overcome
% that? One issue is that the temperature is an integer. We could add a
% little jitter to make better use of the white space

temp = NEData.DryBulb;
temp = temp + randn(size(temp))/3;
scatter(temp, NEData.SYSLoad, 1)

%%
% We are using more white space but there is still a lot of data. One could
% calculate and display density overlaid as color on top of the dataset
Util.scatplot(temp, NEData.SYSLoad)

%%
% A lot of structure is now evident. Let's try to understand that. Use hour
% of day information to color code the scatter plot
gscatter(temp, NEData.SYSLoad, NEData.Hour, [], [], 1)

%%
% Visualize seasonality of series, grouped by hour

boxplot(NEData.SYSLoad, NEData.Hour, 'jitter', .5)

%%
% Grouped by day of week
NEData.Weekday = weekday(NEData.NumDate);
boxplot(NEData.SYSLoad, NEData.Weekday, 'jitter', .5)

%% Import List of holidays
% Given that demand is much lower on weekends, it stands to reason that it
% would be governed by holidays as well. Here we import a list of New
% England holidays that span the historical date range and combine it with
% our data set

holidays = readtable('Data/Holidays.csv');
holidays.NumDate = datenum(holidays.Date);
NEData.IsHoliday = ismember(floor(NEData.NumDate), holidays.NumDate);
NEData.IsWeekend = ismember(NEData.Weekday, [1 7]);

%% 
% Assess impact of holidays on load using combined box plot

boxplot(NEData.SYSLoad, [NEData.Weekday NEData.IsHoliday], 'jitter', .5)
title('SYSLoad grouped by weekday (1-7) and isHoliday (0-1)');

%%
% Serial correlation is strongly present in this series. We can verify that
% by computing a cross correlation. Notice the strong auto-correlation at
% lags of 24 (1 day) and 168 (1 week). 

lags = 200;
c = xcorr(NEData.SYSLoad, lags, 'coeff');
plot(-200:200, c); grid on;
xlabel('lag'); ylabel('autocorrelation');
title('Autocorrelation function of SYSLoad');

%% Select Predictors
% Based on the observed relationships, the following predictors are likely
% to influence load and should be incorporated in a model:
% 
% * Dry bulb temperature
% * Dew point
% * Hour of day
% * Day of the week
% * Holiday flag
% * Weekend flag
% * Load from the same hour the previous day (24 period lag)
% * Load from the same hour and same day from the previous week (168 period
% lag)
%

[ps, X, y, dates, labels] = genPredictors(NEData, holidays.NumDate);

%% Regression Structure
% Notice how the prediction/forecast problem is posed as a regression
% problem. Each row corresponds to one historical observation of the
% response variable SYSLoad and the predictors known at the time of making
% the forecast (temperature, calendar information and past load). In
% practice weather may not be known deterministically but may only be a
% forecast. 
%
% We must also respect causality. Here since we are interested in a 24-hour
% forecast, only data known prior to 24 hours before the forecast time can
% be used. If the forecast period was 48 hours, for example, we would not
% be able to use the PreviDayLoad predictor. 

%% Split the dataset to create a Training and Test set
% The dataset is divided into two sets, a _training_ set which includes 
% data from 2008 to 2012 and a _test_ set with data from 2013. The training
% set is used for building the model (estimating its parameters). The test
% set is used only for forecasting to test the performance of the model on 
% out-of-sample data. This also mimics how a forecaster may be created and
% used in reality, forecasting "future" unseen data. 

% Create test set and save for later
trainInd = NEData.NumDate >= datenum('2008-01-01') & ...
           NEData.NumDate <  datenum('2013-01-01');
testInd = NEData.NumDate >= datenum('2013-01-01');

testX = X(testInd,:);
testY = NEData.SYSLoad(testInd);
testS = ps(testInd,2:end);
testDates = dates(testInd);

% Create training & validation sets

trainX = X(trainInd,:);
trainY = NEData.SYSLoad(trainInd);
trainS = ps(trainInd,2:end);
trainDates = dates(trainInd);

save(['Data' filesep 'trainSet'], 'trainDates', 'trainX', 'trainY', 'trainS')
save(['Data' filesep 'testSet'], 'testDates', 'testX', 'testY', 'testS')
