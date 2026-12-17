function t = importFlightDataFile(filename, startRow, endRow)
% Import flight arrivals/departures data file
% 
% This function reads in data from the files that comprise the flight
% arrivals/departure data set and converts certain columns to categorical
% variables. It returns a table containing the imported data. 
% 
% Syntax:
% t = importFlightDataFile(filename, startRow, endRow)
%
% Inputs:
% filename: Name of CSV file that contains data
% startRow: Row number in file to start reading from
% endRow: Last row number read in, to read in until end of file use Inf.
%
% Defaults for startRow and endRow are 2 and Inf.

% Process inputs
if nargin<=2
    startRow = 2;
    endRow = Inf;
end
N = endRow-startRow;
% Open and read file
fid = fopen(filename);
c = onCleanup(@()fclose(fid));
if startRow > 2
    skip = startRow-2;
    textscan(fid,'%*[^\n]',skip,'delimiter',',','headerlines',1,'TreatAsEmpty','NA');
end
data = textscan(fid,'%f%f%f%f%f%f%f%f%s%f%s%f%f%f%f%f%s%s%f%f%f%f%s%f%f%f%f%f%f',N,'delimiter',',','headerlines',1,'TreatAsEmpty','NA');

% Read headers
frewind(fid);
h = textscan(fid,repmat('%s',1,length(data)),1,'delimiter',',');

% Convert to table
t = table(data{:});
t.Properties.VariableNames = [h{:}];
t.Origin = categorical(t.Origin);
t.Dest = categorical(t.Dest);
t.CancellationCode = categorical(t.CancellationCode);
t.TailNum = categorical(t.TailNum);
t.UniqueCarrier = categorical(t.UniqueCarrier);
