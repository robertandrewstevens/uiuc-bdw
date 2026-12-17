%% Electricity Load Forecasting - Training & Validating Models
% This example demonstrates building and validating a short term
% electricity load forecasting model. It fits Linear Regression, Neural
% Network and Regression Tree models to the training set and compares their
% performance on a hold out test set. 

% Copyright 2014 The MathWorks, Inc.

%% Import Training Set
% Import a dataset to train the predictive models. The predictors &
% response for the regression problem have already been computed. For more
% information, refer to script1_Data.m

clear
load(['Data' filesep 'trainSet'])

%% Regression
% Fit and examine a simple linear model to the dataset. This model has a
% small number of parameters, each of which is significant and purports to
% have a "good" R2 metric. 

lm = fitlm(trainS)

%% Regression Performance
% Evaluate the performance of the regression model using the mean absolute
% percent error metric, which is commonly used in electricity demand
% forecasting applications. 

fprintf('Linear Model Training set MAPE: %0.2f%%\n', ...
    mape(trainY, predict(lm, trainS))*100);

%% Regression 2
% Expand the model to include the following
% * Categorical variable expansion
% * Higher order terms
% * Stepwise removal of insignificant terms

lm2 = stepwiselm(trainS, 'purequadratic', 'CategoricalVars', {'Hour', 'Weekday'}, ...
    'Upper', 'purequadratic')

fprintf('Adv. Linear Model Training Set MAPE: %0.2f%%\n', ...
    mape(trainY, predict(lm2, trainS))*100)

%% Parallel Computing Environment
% Many MATLAB algorithms can take advantage of parallel processing to speed
% up calculations. Here we open a pool of workers to harness the full
% computational capabilities of the CPU running this script

if isempty(gcp('nocreate'))
    parpool('local', 2)
end


%% Neural networks
% Fit a feed-forward Neural Network to solve the regression problem. The
% network can be estimated and evaluated using the interactive Neural
% Fitting Tool (nftool) app. The app automatically generates code, which
% has been included below to do the same work programmatically.

reTrain = false;
if reTrain || ~exist(['Models' filesep 'NNModel.mat'], 'file')
    rng default
    nn = fitnet(20);
    nn = train(nn, trainX', trainY', 'useParallel', 'yes', 'showResources', 'yes');
    save(['Models' filesep 'NNModel.mat'], 'nn')
else
    load(['Models' filesep 'NNModel.mat'], 'nn')
end

fprintf('Neural Net Training set MAPE: %0.2f%%\n', ...
    mape(trainY, nn(trainX')')*100);



%% Ensemble Regression Tree
% Train a bagged regression tree model on the same data set. Bagging
% involves building an ensemble of trees, each trained on a resampled
% subset of the training set. During prediction, each tree creates a
% forecast and the average of all forecasts is taken. This can produce a
% strong classifier. 

opts = statset('UseParallel', 'always');
tb = TreeBagger(50, trainX, trainY, 'method', 'regression', ...
                'OOBVarImp', 'on', 'options', opts);

fprintf('Treebagger Training set MAPE: %0.2f%%\n', ...
    mape(trainY, predict(tb, trainX))*100);

%% Ensemble Predictor importance
% One of the benefits of using an ensemble is that each tree has some
% portion of the dataset it hasn't seen yet (out of bag observations).
% These can be used to perform validation of the model and also measure
% quantities like variable importance. 

barh(tb.OOBPermutedVarDeltaError);
set(gca,'YTick',1:size(trainX,2),'YTickLabel',trainS.Properties.VariableNames(1:end-1));
title('Feature importance'); 

% Compact the model before saving
tb = compact(tb);
save Models/TBModel.mat tb

%% Compare Models on Validation Set
% Model performance so far has been reported only on the training set. A
% true measure of the generalization capability of the model is measured by
% its performance on a holdout dataset. For example, even though the bagged
% regression tree has a lower MAPE on the training set than the Neural net
% it has a higher MAPE on the test set indicating that it is likely to have
% overfit to the training set. 

load(['Data' filesep 'testSet.mat'])
predTest = [predict(lm,testS) predict(lm2, testS) nn(testX')' predict(tb, testX)];
predTrain = [predict(lm, trainS) predict(lm2, trainS) nn(trainX')' predict(tb, trainX)];

perfTest = mape(testY, predTest);
perfTrain = mape(trainY, predTrain);

bar([perfTrain;perfTest]'*100); set(gca,'XTickLabel', {'LM', 'LM2', 'NN', 'TB'});
ylabel('MAPE (%)'); title('Comparison of models on training & test set');

%% Close pool

delete(gcp('nocreate'));
