rot=readtable('cronin_ITSLIVE_MATLAB.csv');
norot=readtable('cronin_ITSLIVE_MATLAB_no_rot.csv');

path='C:\Cambridge\Antarctica_23-34\T2\processed_resurvey\cronin_strain';
%%file='processed-no-rotation.csv';
%file='processed.csv';
file= 'processed_vel_corr.csv';
f=strcat(path,'\',file);
table=readtable(f);
%%% this doesn't work the way you want it to, as  it ends up slicing your
%%% grid data into 151x151 elements rather than a clean 151x1 array
x=[];
y=[];
%%% get a new set of x,y nearest for use
for i=1:length(table.centerx)
    x=[x,floor((table.centerx(i)+83237)/250)];
    y=[y,floor((1959130-table.centery(i))/250)];
end

