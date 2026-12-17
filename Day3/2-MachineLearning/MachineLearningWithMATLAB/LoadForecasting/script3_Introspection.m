%% Understanding Predictive Models
% In the previous script (script2_Modeling) we fit Neural Network,
% Regression Tree Ensemble and Linear Regression models and compared their
% performance on the training and test set. In this script, we attempt to
% understand the nuances of the predictive performance of the two best
% models and build confidence around the forecasts. 

% Copyright 2014 The MathWorks, Inc.

%% Load Test Data
% Load the hold-out period's data set for testing the models' performance

clear; clc;
load(['Data' filesep 'testSet.mat'])
load(['Models' filesep 'NNModel.mat'], 'nn')
load(['Models' filesep 'TBModel.mat'], 'tb')

%% Test Period Predictions versus Actuals
% Evaluate the 24-hour ahead predictions made by the models in the test
% period against the actual observed load. We can learn a lot from this
% chart. For instance, one can try to detect where the model performs well
% and where it breaks down. You can use the Data Linking and Data Brushing
% feature in the plot window to identify areas of high error. 

predNN = nn(testX')';
predTB = predict(tb, testX);

Util.fitPlot(testDates, [predNN predTB testY], [1-predNN./testY 1-predTB./testY], {'NN', 'TB'});

%% When do the models fail?
% From the previous chart, it is clear that the model can sometimes over or
% underpredict load. Here are some of those instances:
% Overpredicts: Jan 1, Feb 09, May 27, Jul 04, Jul 25, Nov 28, Dec 24-25
% Undepredicts: Jan 2, Jan 21, Jun 3, Jun 17&24, Jul 14, Nov 24, Dec 26
% What are some of the reasons behind these errors? 

% Let's take a look at some of these to understand why
% July 25
i = find(testDates == datenum('July 25 2013'));
figure; plot(testDates(i-143:i+96), testX(i-143:i+96,1:2)); Util.dynamicDateTicks; grid on
title('Unexpected cold front on July 25 (overpredicted)'); ylabel('Temperature ^oF');
legend('DryBulb','DewPoint');

% Feb 09
x = imread('Data\Feb09.png');
figure('position',[200 100 560 724]);
image(x)
axis image; axis off
title('Overprediction Feb 09');

% Jun 24
x = imread('Data\Jun24.png');
figure('position',[100 100 805 479]); 
image(x)
axis image
axis off;
title('Underprediction June 24');

%% Error Distribution
% We can examine the distribution of the error (or percentage error) as a
% whole to determine if the model is well fit. 

resNN = testY - predNN;
pctErrNN = 1-predNN./testY;
subplot(2,2,1);
probplot(resNN);
title('NN Error Probability Plot'); 
subplot(2,2,2);
probplot(pctErrNN);
title('NN Percent Error Probability Plot'); 
subplot(2,2,3);
c = xcorr(resNN, 200, 'coeff');
plot(-200:200, c); grid on; ylim([0 1]);
title('NN Error Autocorrelation');
subplot(2,2,4);
c = xcorr(pctErrNN, 200, 'coeff');
plot(-200:200, c); grid on; 
title('NN Percent Error Autocorrelation');

%% Regression Error Curves
% Instead of a single metric to evaluate the performance of a predictive
% model, we can instead measure what portion of the models predictions fall
% within different error bands around the true value. This leads to what is
% called a Regression Error Curve, a concept similar to Receiver Operating
% Characteristics for classification models.

preds = [predNN predTB];
clf
cols = 'gbr';
for i = 1:size(preds,2)
    errpct = abs(preds(:,i)./testY - 1);
    [tols, pcts] = Util.rec(errpct);
    line(tols, pcts*100, 'LineWidth', 2, 'Color', cols(i));
end
legend('NN','TB');
xlabel('Tolerance of forecast (MAPE) %');
ylabel('Percent of forecasts within tolerance');
grid on; title('Regression Error Curve for Load Forecast models on validation set');


%% Forecast Confidence 
% We can use what we have learned about the errors made on the training set
% for the predictive models in building confidence bands around our
% prediction. This can help when using the forecasts by being able to plan
% for a range of values instead of a single point forecast. 
%
% To generate these confidence limits, we look at percentiles of the
% prediction error at different levels of the prediction. That way if the
% forecast value is high the error bars can be different than if the
% forecast value is low. We have enough training data for us to make this
% estimation giving us more accurate confidence bounds. 

load(['Data' filesep 'trainSet.mat'], 'trainX', 'trainY')
trainPred = nn(trainX')';
errorModel = errorPercentiles(trainY, trainPred);
pctErrNN = trainPred - trainY;

scatter(trainPred, pctErrNN, 1)
hold on;
stairs(errorModel.RespBinEdges, errorModel.Errors([1:end end],:))
xlabel('Predicted Load (Training set)');
ylabel('Prediction Error (Training set)');
grid on;

%% Forecast Confidence Bars
% The function forecastPercentiles adds the prediction intervals around the
% point forecast to generate forecast bands. These bands are shown for the
% first 7 days for the test period. The function also tests what proportion
% of the test set falls within the various confidence bands. This can help
% us verify the accuracy of the bands. 

[predNNConf, testYWithin] = forecastPercentiles(predNN, errorModel, testY);

% Plot forecast with confidence intervals
clf
nPeriods = 168;
Util.fanChart(testDates(1:nPeriods), predNNConf(1:nPeriods,2:end-1));
line(testDates(1:nPeriods), predNN(1:nPeriods), 'Color', 'b');
Util.dynamicDateTicks; title('Forecast with 10% confidence bands for test period');
grid on;

disp('For the test period, % of actuals within each confidence band');
disp(testYWithin)

%% Save error percentiles for production use
% Save the error models for use in the final forecasting function

errorModel = errorPercentiles(trainY, nn(trainX')');
save(['Models' filesep 'NNModel.mat'], 'errorModel', '-append')

errorModel = errorPercentiles(trainY, predict(tb,trainX));
save(['Models' filesep 'TBModel.mat'], 'errorModel', '-append')

%% Generate Test Period Forecasts
% Create a comparison of forecast and actual load for every week in the
% test set. For reporting purposes. 

generateCharts = true;
if generateCharts
    err = [1-predNN./testY 1-predTB./testY]*100;
    step = 168*2;
    for i = 0:step:length(testDates)-step
        clf;
        Util.fitPlot(testDates(i+1:i+step), [preds(i+1:i+step,:) testY(i+1:i+step) ], ...
            err(i+1:i+step,:), {'NN','TB'});
        title(sprintf('Percent Errors. MAPE: %0.2f%%', mean(err(i+1:i+step))));
        axis tight
        snapnow
    end
end
