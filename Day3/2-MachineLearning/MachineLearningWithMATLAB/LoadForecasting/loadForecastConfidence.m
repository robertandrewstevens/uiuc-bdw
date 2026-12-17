function [y, confband] = loadForecastConfidence(date, temperature, isHoliday, model, conf, path, axH)
% LOADFORECASTCONFIDENCE performs a day-ahead load forecast using a pre-trained
% Neural-Network or Bagged Regression Tree model and also produces a
% confidence band around the forecast
%
% USAGE:
% y = loadForecastConfidence(date, temperature, isHoliday, model, conf, path)

% Copyright 2014 The MathWorks, Inc.

% Process inputs
date = datenum(date);
if date < 7e5 % Convert from Excel numeric date to MATLAB numeric date if necessary
    date = x2mdate(date);
end

if nargin < 4 || isempty(model)
    isNN = true;
else 
    isNN = (isnumeric(model) || islogical(model)) && model == 1 || ischar(model) && strcmpi(model,'NN');
end

if nargin < 5 || isempty(conf)
    conf = 50;
end

if nargin < 6 || isempty(path)
    path = fullfile(pwd,'Models');
end

if nargin < 7 || isempty(axH)
    axH = gca;
end

% Check if date is a holiday
if iscell(isHoliday)
    isHoliday = isHoliday{1};
end
isWeekend = ismember(weekday(date),[1 7]);

% Import historical loads from the database

% Import historical loads from MAT file
s = load(['Data' filesep 'ISONECA_Table.mat']);
data = s.NEData;
ind = data.NumDate >= date-7 & floor(data.NumDate) <= date-1;
data = data(ind,:);

if isempty(data.SYSLoad)
    error('Not enough historical data for forecast.');
end
    
%ave24 = filter(ones(24,1)/24, 1, data.SYSLoad);
loadPredictors = [data.SYSLoad(1:24) data.SYSLoad(end-23:end)];% ave24(end-23:end)];

% Create predictor matrix
% Drybulb, Dewpnt, Hour, Day, isWkDay, PrevWeek, PrevDay, Prev24
X = [temperature (1:24)' weekday(date)*ones(24,1) isHoliday*ones(24,1) isWeekend*ones(24,1) loadPredictors];

% Perform prediction
if isNN
    model = load(fullfile(path,'NNModel.mat'));
    y = sim(model.nn, X')';
else
    model = load(fullfile(path,'TBModel.mat'));
    y = predict(model.tb, X);
end
forecastPctl = forecastPercentiles(y, model.errorModel);
forecastPctl(:,(1+end)/2) = y;
confLimits = 50 - conf/2*[1 -1];
idx = ismember(model.errorModel.ErrPctls,confLimits);
confband = forecastPctl(:,idx);

% Create load profile plot
cla(axH);
fig = ancestor(axH,'figure');
if isdeployed
    set(fig,'Visible','off')
end
Util.fanChart(1:24, forecastPctl/1e3, [], [], 'Parent', axH);
line(1:24, confband/1e3); 
xlabel('Hour');
ylabel('Load (x1000 MW)');
%title(sprintf('Load Forecast Profile for %s', datestr(date)))
grid(axH,'on');
%legend('NeuralNet','BaggedTree','Location','best');
if isdeployed
    print -dmeta
end



%#function TreeBagger
%#function CompactTreeBagger
%#function network
%#function network\sim
%#function mae