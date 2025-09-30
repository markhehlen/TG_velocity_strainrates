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


X=linspace(-83237, -83237+4571*250, 4571);
Y=linspace(1959130,1959130-3982*250, 3982);
qe1=quiver(X,Y,(abs(e1)).^(1/4).*e1_U,sqrt(abs(e1)).^(1/4).*e1_V,  'blue', ShowArrowHead='off');
hold on
%qe1m=quiver(X,Y,-e1_U,-e1_V,0.5, 'blue', ShowArrowHead='off');
qe2=quiver(X,Y,(abs(e2)).^(1/4).*e2_U,(abs(e2)).^(1/4).*e2_V, 'red', ShowArrowHead='off');
%qe2m=quiver(X,Y,-e2_U,-e2_V,0.5, 'red', ShowArrowHead='off');
xlim([537795 543715])
ylim([1505154 1509480])
title('Principal Strain Axes, T2');
xlabel('Easting, meters UTM 13S');
ylabel('Northing, meters UTM 13S');


path='C:\Cambridge\Antarctica_23-34\T2\processed_resurvey';
file='resurvey_gpstime_joined_with_vel_and_errors.csv';

survey=readtable(strcat(path,'\',file));
scatter(survey.Easting, survey.Northing, 'diamond', 'black', 'filled', MarkerEdgeColor='black', MarkerFaceAlpha=0.25, MarkerEdgeAlpha=1);

legend('Axis of Maximum Extension', 'Axis of Minimum Extension',  'Node Locations');

hold off

figure()
quiver(table.centerx, table.centery, table.translational_x, table.translational_y)
title('strain center translational velocities')

figure()
quiver(x,y,vx(y,x),vy(y,x),10)
title('ITS_LIVE velocities')

figure()
quiver(x, y, e1(y,x).*e1_U(y,x),e1(y,x).*e1_V(y,x), 5)
hold on
quiver(x, y, e2(y,x).*e2_U(y,x),e2(y,x).*e2_V(y,x),5)
hold off
title('logarithmic strain principal axes - scaled')
legend('Axis of Maximum Extension', 'Axis of Minimum Extension')

figure()
quiver(table.centerx, table.centery, table.eigenvalue1.*table.e1_U, table.eigenvalue1.*table.e1_V)
hold on
quiver(table.centerx, table.centery, table.eigenvalue2.*table.e2_U, table.eigenvalue2.*table.e2_V)
title('instantaneous strain principal axes - scaled')
legend('Axis of Maximum Extension', 'Axis of Minimum Extension')