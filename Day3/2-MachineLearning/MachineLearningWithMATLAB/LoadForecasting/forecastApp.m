function varargout = forecastApp(varargin)
% Load Forecasting App

% Copyright 2014 The MathWorks, Inc.

% Set up shared variables
handles = struct;

forecastAppLoadGUI();
forecastAppInitialize();

set(handles.figh,'Visible','on');
% And we're done!


% ------------ Initialization Functions ----------------
function forecastAppLoadGUI()
	% Load figure
	figname = 'forecastApp.fig';
	try
		figh = hgload(figname,struct('Visible','off'));
	catch %#ok<CTCH>
		error('Error loading %s', figname);
	end
	% Dynamically set figure location to users default
	defpos = get(0,'DefaultFigurePosition');
	set(figh,'Units','Pixels');
	curpos = get(figh,'Position');
	set(figh, 'Position',[defpos(1:2)+defpos(3:4)/2-curpos(3:4)/2 curpos(3:4)]);
	% Set background color so that it looks consistent regardless of windows theme
	% set(figh,'Color',get(0,'defaultUicontrolBackgroundColor'));
	% Populate handles structure (find objects with non-empty tags)
	objhan = findobj(figh,'-regexp','tag','.+');
	tagsandobjs = [get(objhan,'tag') num2cell(objhan)].';
	handles = struct('figh', figh, tagsandobjs{:});
	% Set figure properties and callbacks:
	forecastAppSetCallbacks();
end

function forecastAppSetCallbacks()
	%Template:
	%set(handles.COMPONENTNAME,'Callback',@CALLBACKFUNCTION1);
	%set(handles.COMPONENTNAME,'ButtonDownFcn',@(varargin)CALLBACKFUNCTION2(INPUTS));
    set(handles.button_Forecast, 'Callback', @doForecast);
    set(handles.button_Cal, 'Callback', @pickDate);
    set(handles.button_Report, 'Callback', @doReport);
    set(handles.uitoggletool1,'OnCallback',@(varargin)zoom(handles.figh,'on'))
    set(handles.uitoggletool1,'OffCallback',@(varargin)zoom(handles.figh,'off'))
    set(handles.uitoggletool3,'OnCallback',@(varargin)pan(handles.figh,'on'))
    set(handles.uitoggletool3,'OffCallback',@(varargin)pan(handles.figh,'off'))
    set(handles.uitoggletool4,'OnCallback',@(varargin)datacursormode(handles.figh,'on'))
    set(handles.uitoggletool4,'OffCallback',@(varargin)datacursormode(handles.figh,'off'))
    
end

function forecastAppInitialize()
	% Set up the components and figure before making it visible
	% set(handles.figh,'Position',...
	% set(handles.COMPONENTNAME, 'PROPERTY', value);
    cla(handles.axes_Forecast);
    set(handles.axes_Forecast,'Visible','off');
    
    set(handles.ed_Date, 'String', '4/1/2009');
    set(handles.ed_Path, 'String', fullfile(pwd,'Models'));
    
end

% ------------ Callback Functions ----------------
    function doForecast(varargin)
        try
            [date, holiday, temp, model, confidence, path] = getInputs();
        catch % Error occurred
            return;
        end
        [y, cb] = loadForecastConfidence(date,temp,holiday,model,confidence,path,handles.axes_Forecast);
        set(handles.axes_Forecast,'Visible','on');
        cb = arrayfun(@(x){sprintf('%0.0f', x)},cb);
        confBand = strcat(cb(:,1),{' - '},cb(:,2));
        tab = get(handles.table_Forecast,'Data');
        %tab(:,4) = num2cell(y);
        tab(:,4) = arrayfun(@(x){sprintf('%0.0f', x)},y);
        tab(:,5) = confBand;
        set(handles.table_Forecast,'Data',tab);
        headers = get(handles.table_Forecast,'ColumnName');
        headers{5} = sprintf('%d%% Conf. Band', confidence);
        set(handles.table_Forecast,'ColumnName', headers);
        
    end

    function doReport(varargin)
        web(fullfile(pwd,'html','script3_Introspection.html'));
    end

    function [date, holiday, temp, model, confidence, path] = getInputs()
        date = getForecastDate();
        holiday = get(handles.check_Holiday,'Value');
        model = get(handles.pop_Model, 'Value');
        conf = get(handles.pop_Confidence, 'String');
        confidence = str2double(strrep(conf{get(handles.pop_Confidence, 'Value')},'%',''));
        tab = get(handles.table_Forecast,'Data');
        try
            temp = cell2mat(tab(:,2:3));
        catch ME
            errordlg('Invalid temperature data');
            rethrow(ME);
        end
        if ~all(size(temp) == [24 2])
            errordlg('Invalid or missing temperature data');
            error('Invalid or missing temperature data');
        end
        path = get(handles.ed_Path,'String');
    end

    function pickDate(varargin)
        try
            date = getForecastDate();
        catch
            date = datenum('4/1/2009');
        end
        date = Util.uical(date);
        set(handles.ed_Date,'String',datestr(date));

    end

    function date = getForecastDate()
        date = get(handles.ed_Date,'String');
        try
            date = datenum(date);
        catch ME
            errordlg('Invalid date');
            rethrow(ME);
        end
        
    end
end

