%%% load cronin strain files
%%% iteratre over the files
%%% find nearest
%%% compare exx, exy, eyy
%%% compare e1, e1 angle, e2, e2 angle

%%% make a note -- comparing the larger triangles to nearest values from a
%%% single cell doesn't actually make sense, we will need some sort of
%%% averaging of the strain inside the triangle. hhmmmmmm.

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
%{
function x,y = find_nearest(centerx,centery)
    x=floor((centerx+83237)/250);
    y=floor((1959130-centery)/250);
end
%}

function fig = plot_scatter(vel_dat, field_dat, table)
    for i = 1:length(table.centerx)
        [x,y] = find_nearest(table.centerx(i), table.centery(i));
        fig = scatter(field_dat(i), vel_dat(y,x));
        hold on
    end
end
%figure()
%scatter(table.eigenvalue1,diag(e1(y,x)));
%
figure('Name', 'eigen1')
corrplot([table.eigenvalue1,diag(e1(y,x))]);

figure()
X=linspace(-83237, -83237+4571*250, 4571);
Y=linspace(1959130,1959130-3982*250, 3982);
qe1=quiver(table.centerx,table.centery,table.e1_U,table.e1_V,0.5, 'Color', '#77AC30', ShowArrowHead='off');
hold on
%qe1m=quiver(table.centerx,table.centery,-table.e1_U,-table.e1_V,0.5, 'Color','#77AC30', ShowArrowHead='off');
qe2=quiver(table.centerx,table.centery,table.e2_U,table.e2_V, 0.5, 'magenta', ShowArrowHead='off');
%qe2m=quiver(table.centerx,table.centery,-table.e2_U,-table.e2_V,0.5, 'magenta', ShowArrowHead='off');
scatter(survey.Easting, survey.Northing, 'diamond', 'black', 'filled',MarkerEdgeColor='black', MarkerFaceAlpha=0.25, MarkerEdgeAlpha=1);
xlim([537795 543715])
ylim([1505154 1509480])

hold off


%figure()
%scatter(table.translational_x, diag(vx(y,x)))
figure('Name','vx')
corrplot([table.translational_x, diag(vx(y,x))])
%figure()
%scatter(table.translational_y, diag(vy(y,x)))
figure('Name','vy')
corrplot([table.translational_y, diag(vy(y,x))])

%figure()
%scatter(table.e_xx, diag(exGrid(y,x)))
figure('Name', 'exx')
corrplot([table.e_xx, diag(exGrid(y,x))])


%%% make a list of the coordinate points and assemble the strain grid from
%%% alley. 

%% E(1:151)={zeros(2)};
%% for n=1:151
%% E{n}=[exGrid(y(n),x(n)), exyGrid(y(n),x(n));exyGrid(y(n),x(n)), eyGrid(y(n),x(n))]
%% end

%% similary for computing S, Q for Polar Decomposiiton
%{
S(1:151)={zeros(2)};
Q(1:151)={zeros(2)};
for n =1:151
S{n}=sqrt(transpose(E{n})*E{n});
Q{n}=E{n}*inv(S{n});
end
%}
