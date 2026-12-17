%% Test production model
% This script quickly tests the load forecast function which will be used
% to deploy the predictive model

% Copyright 2014 The MathWorks, Inc.

%% Inputs
% Define the necessary inputs for the day of the forecast. Historical data
% will be imported by the forecast function as necessary to generate the
% lagged predictors

clear
date = 'May 7, 2013';
isHoliday = false;
dryBulb = [58 56 56 56 55 54 55 55 56 58 60 61 62 63 64 64 64 63 62 61 60 60 60 60]';
dewPnt  = [51 50 50 50 50 49 50 51 52 52 52 52 52 52 52 52 54 55 56 57 58 58 58 58]';
model = 'NN';
confidenceBand = 80;

%% Compute Forecast
% Generate forecast and confidence bands

forecast = loadForecastConfidence(date, [dryBulb dewPnt], isHoliday, ...
           model, confidenceBand, 'Models');