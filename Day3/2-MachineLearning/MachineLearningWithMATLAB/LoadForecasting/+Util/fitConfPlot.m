function fitConfPlot(dates, actual, forecast)
% FITCONFPLOT  Visualization of actual series, forecast series with
% confidence bounds and errors
%
% SYNTAX:
% fitConfPlot(dates, actual, pred)

% Copyright 2014 The MathWorks, Inc. 
ax1 = subplot(2,1,1);
fanChart(dates, forecast);
line(dates, actual, 'Color', 'b');
title('Data & Model Prediction');
grid on
ax2 = subplot(2,1,2);
plot(dates, actual - forecast(:,ceil(end/2)));
grid on;
title('Residuals');
linkaxes([ax1 ax2], 'x');
dynamicDateTicks([ax1 ax2], 'linked');

