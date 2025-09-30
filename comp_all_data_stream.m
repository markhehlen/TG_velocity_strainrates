%% lets load all the applicable data, calculated in matlab

%{
'istrain_on_nodes_no_rotation.csv'          'istrain_on_itslive_no_rotation.csv'
'istrain_on_nodes.csv'                      'istrain_on_itslive.csv'

'lstrain_on_nodes.csv'                      'lstrain_on_itslive.csv'
%}

inode_nr=readtable('istrain_on_nodes_no_rotation.csv');
inode=readtable('istrain_on_nodes.csv');
lnode=readtable('lstrain_on_nodes.csv');

ilive_nr=readtable('istrain_on_itslive_no_rotation.csv');
ilive=readtable('istrain_on_itslive.csv');
llive=readtable('lstrain_on_itslive.csv');

ilive23=readtable('istrain_on_itslive20232024.csv');



%%% FILL THESE IN!!!!!

%%%%% set analyses you want to see (as =1 true, =0 false)
max_extension_angle=0;
physical_plot = 1;

methods_by_eigen = 0;
methods_by_eigen_derotated = 0;  %% note de-rotated e1U,e1V, e2U,e2V and lambda 1,2 need to be recalcuated from exy +/- omega
methods_by_eigen_norotation = 0;

data_by_eigen = 1;
data_by_eigen_derotated = 0;  %% note de-rotated e1U,e1V, e2U,e2V and lambda 1,2 need to be recalcuated from exy +/- omega
data_by_eigen_norotation = 0;

methods_by_principal = 0;
methods_by_principal_derotated = 0;  %% note de-rotation means we will need to find the new theta_p to rotate the strain tensor by to get principal
methods_by_principal_norotation = 0;

data_by_principal = 0;
data_by_principlal_derotated = 0;  %% note de-rotation means we will need to find the new theta_p to rotate the strain tensor by to get principal
data_by_principal_norotation = 0;



%% OKAY STOP FILLING THINGS IN
   
    %so.. the velocity data are quiet different, particularly over the onse
    %area, itslive is very smoothed and omnidirectional. note we do not
    %resolve the whole shear margin, but rather what appears to be perhaps
    %half of it. anyway, the correlation is horrid there, and may ruin the
    %assessment if thats the main takeaway.

    %% so if you want to look at the fast zone, which kicks in around node center 7 (between physical nodes 11067 and 11078 (centerally on node 17071, rather than at the base station between 17051-17056)
    %% go ahead and use this list as the inputs of the data table calls to reference the correct values.

list=horzcat([1:7],[11:23],[31:54],[56],[71:92],[94],[111:121],[131:136]);


    %% slide data to [list]
inode=inode(list,:);
inode_nr=inode_nr(list,:);
lnode=lnode(list,:);
ilive=ilive(list,:);
ilive_nr=ilive_nr(list,:);
llive=llive(list,:);

ilive23=ilive23(list,:);

%%

%% eigenflip - Standardize all e1U components as negative, all e2V components as postive
inode=eigenflip(inode);
inode_nr=eigenflip(inode_nr);
lnode=eigenflip(lnode);

ilive=eigenflip(ilive);
ilive_nr=eigenflip(ilive_nr);
llive=eigenflip(llive);

ilive23=eigenflip(ilive23);


%% by method

%% angle between maximum extension

if max_extension_angle

    %velocity data
    theta_method_nodes=[];
    for i=1:height(inode)
        e1_i=[inode.vx(i),inode.vy(i)];
        e1_l=[llive.vx(i),llive.vy(i)];
        len_e1_i=sqrt(inode.vx(i)^2+inode.vy(i)^2);
        len_e1_l=sqrt(llive.vx(i)^2+llive.vy(i)^2);
        theta_method_nodes(i)=acos(dot(e1_i,e1_l)/(len_e1_i*len_e1_l));
        if theta_method_nodes(i) > 2*pi
            theta_method_nodes(i)=theta_method_nodes(i)-2*pi;
        end
        if theta_method_nodes(i)<0
            theta_method_nodes(i)=theta_method_nodes(i)+2*pi;
        end

    end
    fprintf('mean velocity angle mismatch: %0.2f radians or %0.2f degrees \n', mean(theta_method_nodes(~isnan(theta_method_nodes))), mean(theta_method_nodes(~isnan(theta_method_nodes)))*180/pi);
    figure();
    rose(theta_method_nodes, 180);
    title('stream angle bewteen velocity data');
    saveas(gcf,'figs/stream angles_velocity.png');

    theta_method_nodes=[];
    for i=1:height(inode)
        e1_i=[inode.e1U(i),inode.e1V(i)];
        e1_l=[lnode.e1U(i),lnode.e1V(i)];
        theta_method_nodes(i)=acos(dot(e1_i,e1_l));
        if theta_method_nodes(i) > pi/4
            %fprintf('issue at point %i. i-node lambdas: %d, %d. l-node lambdas: %d, %d \n', i,inode.lambda1(i), inode.lambda2(i), lnode.lambda1(i), lnode.lambda2(i));
        end
    end
    fprintf('mean method on nodes angle mismatch = %0.2f radians or %0.2f degrees \n', mean(theta_method_nodes(~isnan(theta_method_nodes))), mean(theta_method_nodes(~isnan(theta_method_nodes))*180/pi));
    figure();
    rose(theta_method_nodes, 180);
    title('stream angle bewteen axes of max extensions on nodes');
    saveas(gcf,'figs/stream angles_method_nodes.png');

    theta_method_nodes_nr=[];
    for i=1:height(inode_nr)
        e1_i=[inode_nr.e1U(i),inode_nr.e1V(i)];
        e1_l=[lnode.e1U(i),lnode.e1V(i)];
        theta_method_nodes_nr(i)=acos(dot(e1_i,e1_l));
        %fprintf('issue at point %i. i-node lambdas: %d, %d. l-node lambdas: %d, %d \n', i,inode_nr.lambda1(i), inode_nr.lambda2(i), lnode.lambda1(i), lnode.lambda2(i));
    end
    fprintf('mean method on nodes_nr angle mismatch = %0.2f radians or %0.2f degrees \n', mean(theta_method_nodes_nr(~isnan(theta_method_nodes_nr))), mean(theta_method_nodes_nr(~isnan(theta_method_nodes_nr))*180/pi));
    figure();
    rose(theta_method_nodes_nr,180);
    title('stream angle bewteen axes of max extensions on nodes (no rotation)');
    saveas(gcf,'figs/stream angles_methods_nodes_nr.png');

    theta_method_live=[];
    for i=1:height(ilive)
        e1_i=[ilive.e1U(i),ilive.e1V(i)];
        e1_l=[llive.e1U(i),llive.e1V(i)];
        theta_method_live(i)=acos(dot(e1_i,e1_l));
        %fprintf('issue at point %i. i-node lambdas: %d, %d. l-node lambdas: %d, %d \n', i,inode_nr.lambda1(i), inode_nr.lambda2(i), lnode.lambda1(i), lnode.lambda2(i));
    end
    fprintf('mean method on live angle mismatch = %0.2f radians or %0.2f degrees \n', mean(theta_method_live(~isnan(theta_method_live))),mean(theta_method_live(~isnan(theta_method_live))*180/pi ));
    figure();
    rose( theta_method_live, 180);
    title('stream angle bewteen axes of max extension on ITS LIVE')
    saveas(gcf,'figs/stream angles_method_live.png');

% by data
    theta_data_i=[];
    for i=1:height(inode)
        e1_i=[inode.e1U(i),inode.e1V(i)];
        e1_l=[ilive.e1U(i),ilive.e1V(i)];
       theta_data_i(i)=acos(dot(e1_i,e1_l));
        %fprintf('issue at point %i. i-node lambdas: %d, %d. l-node lambdas: %d, %d \n', i,inode_nr.lambda1(i), inode_nr.lambda2(i), lnode.lambda1(i), lnode.lambda2(i));
    end
    fprintf('mean data with i-strain angle mismatch = %0.2f radians or %0.2f degrees \n', mean(theta_data_i(~isnan(theta_data_i))), mean(theta_data_i(~isnan(theta_data_i))*180/pi));
    figure();
    rose( theta_data_i, 180);
    title('stream angle bewteen axes of max extension using i-strain')
    saveas(gcf,'figs/stream angles_data_istrain.png');

    theta_data_i=[];
    for i=1:height(inode)
        e1_i=[inode.e1U(i),inode.e1V(i)];
        e1_l=[ilive23.e1U(i),ilive23.e1V(i)];
       theta_data_i(i)=acos(dot(e1_i,e1_l));
        %fprintf('issue at point %i. i-node lambdas: %d, %d. l-node lambdas: %d, %d \n', i,inode_nr.lambda1(i), inode_nr.lambda2(i), lnode.lambda1(i), lnode.lambda2(i));
    end
    fprintf('mean data with i-strain angle mismatch = %0.2f radians or %0.2f degrees \n', mean(theta_data_i(~isnan(theta_data_i))), mean(theta_data_i(~isnan(theta_data_i))*180/pi));
    figure();
    rose( theta_data_i, 180);
    title('stream angle bewteen axes of max extension using i-strain23')
    saveas(gcf,'figs/stream angles_data_istrain23.png');

    theta_data_l=[];
    for i=1:height(llive)
        e1_i=[lnode.e1U(i),lnode.e1V(i)];
        e1_l=[llive.e1U(i),llive.e1V(i)];
         theta_data_l(i)=acos(dot(e1_i,e1_l));
        %fprintf('issue at point %i. i-node lambdas: %d, %d. l-node lambdas: %d, %d \n', i,inode_nr.lambda1(i), inode_nr.lambda2(i), lnode.lambda1(i), lnode.lambda2(i));
    end
    fprintf('mean data with l-strain angle mismatch = %0.2f radians or %0.2f degrees \n', mean(theta_data_l(~isnan(theta_data_l))),mean(theta_data_l(~isnan(theta_data_l)))*180/pi );
    figure();
    rose( theta_data_l, 180);
    title('stream angle bewteen axes of max extension using l-strain')
    saveas(gcf,'figs/stream angles_data_lstrain.png');

end

%% visualize

if physical_plot
    %node locations, raster centers
    figure()
    hold on
    scatter(inode.centerx,inode.centery);
    scatter(lnode.centerx+125, lnode.centery-125);
    title('i-node, l-node locations')
    grid on
    yticks(1505625:250:1509625)
    xticks(537000:250:544000)
    hold off
    saveas(gcf,'figs/stream node_locations.png');

    %% velocity fields
    figure()
    hold on
    quiver(inode.centerx, inode.centery, inode.vx, inode.vy, ShowArrowHead="off");
    quiver(ilive.centerx, ilive.centery, ilive.vx, ilive.vy, ShowArrowHead="off");
    title('stream velocities');
    legend('gnss velocity', 'satellite velocity', 'location','northwest');
    grid on
    yticks(1505625:250:1509625)
    xticks(537000:250:544000)
    hold off
    saveas(gcf,'figs/stream velocity_fields.png');

    figure()
    hold on
    quiver(inode.centerx, inode.centery, inode.vx, inode.vy, ShowArrowHead="off");
    quiver(ilive23.centerx, ilive23.centery, ilive23.vx, ilive23.vy, ShowArrowHead="off");
    title('stream velocities23');
    legend('gnss velocity', 'satellite velocity23', 'location','northwest');
    grid on
    yticks(1505625:250:1509625)
    xticks(537000:250:544000)
    hold off
    saveas(gcf,'figs/stream velocity_fields23.png');
    %% quiver plots method on node
    figure()
    hold on
    %{
    q=quiver(inode.centerx, inode.centery, inode.e1U.*inode.lambda1, inode.e1V.*inode.lambda1,ShowArrowHead='off');
    q2=quiver(lnode.centerx, lnode.centery, lnode.e1U.*lnode.lambda1, lnode.e1V.*lnode.lambda1,ShowArrowHead='off');
    %}
    q=quiver(inode.centerx, inode.centery, inode.e1U, inode.e1V,ShowArrowHead='off');
    q2=quiver(lnode.centerx, lnode.centery, lnode.e1U, lnode.e1V,ShowArrowHead='off');

    title('stream axes of max extension on nodes');
    legend('i-strain', 'l-strain','location', 'northwest');
    grid on
    xlabel('Easting, UTM13 S');
    ylabel('Northing, UTM13 S');
    yticks(1505500:250:1509625);
    ylim([1505500 1509625]);
    xticks(537500:250:543500);
    xlim([537500 543500]);
    hold off
    saveas(gcf,'figs/stream max_extension_nodes.png');

    %% quiver plots live
    figure()
    hold on
    %{
    q=quiver(ilive.centerx, ilive.centery, ilive.e1U.*ilive.lambda1, ilive.e1V.*ilive.lambda1,ShowArrowHead='off');
    q2=quiver(llive.centerx, llive.centery, llive.e1U.*llive.lambda1, llive.e1V.*llive.lambda1,ShowArrowHead='off');
    %}
    q=quiver(ilive.centerx, ilive.centery, ilive.e1U, ilive.e1V,ShowArrowHead='off');
    q2=quiver(llive.centerx, llive.centery, llive.e1U, llive.e1V,ShowArrowHead='off');
    title('stream axes of max extension on ITS LIVE');
    legend('i-strain', 'l-strain','location', 'northwest');
    grid on
    xlabel('Easting, UTM13 S');
    ylabel('Northing, UTM13 S');
    yticks(1505500:250:1509625);
    ylim([1505500 1509625]);
    xticks(537500:250:543500);
    xlim([537500 543500]);
    hold off
    saveas(gcf,'figs/stream max_extension_live.png');

    %% quiver between data i-strain
    figure()
    hold on
    %{
    q=quiver(inode.centerx, inode.centery, inode.e1U.*inode.lambda1, inode.e1V.*inode.lambda1,ShowArrowHead='off');
    q2=quiver(ilive.centerx, ilive.centery, ilive.e1U.*ilive.lambda1, ilive.e1V.*ilive.lambda1,ShowArrowHead='off');
    %}
    q=quiver(inode.centerx, inode.centery, inode.e1U, inode.e1V, 0.25, ShowArrowHead='off', color='b');
    q2=quiver(ilive.centerx, ilive.centery, ilive.e1U, ilive.e1V,0.25, ShowArrowHead='off', color='r');
    q3=quiver(inode.centerx, inode.centery, -inode.e1U, -inode.e1V, 0.25, ShowArrowHead='off', color='b');
    q4=quiver(ilive.centerx, ilive.centery, -ilive.e1U, -ilive.e1V,0.25, ShowArrowHead='off', color='r');
    title('stream axes of max extension using i-strain');
    legend('nodes', 'ITS LIVE','location', 'northwest');
    grid on
    xlabel('Easting, UTM13 S');
    ylabel('Northing, UTM13 S');
    yticks(1505500:250:1509625);
    ylim([1505500 1509625]);
    xticks(537500:250:543500);
    xlim([537500 543500]);
    hold off
    saveas(gcf,'figs/stream max_extension_istrain.png');

    %% quiver between data l-strain
        figure()
    hold on
    q=quiver(lnode.centerx, lnode.centery, lnode.e1U.*lnode.lambda1, lnode.e1V.*lnode.lambda1,ShowArrowHead='off');
    q2=quiver(llive.centerx, llive.centery, llive.e1U.*llive.lambda1, llive.e1V.*llive.lambda1,ShowArrowHead='off');
    title('stream axes of max extension using l-strain');
    legend('nodes', 'ITS LIVE','location', 'northwest');
    grid on
    xlabel('Easting, UTM13 S');
    ylabel('Northing, UTM13 S');
    yticks(1505500:250:1509625);
    ylim([1505500 1509625]);
    xticks(537500:250:543500);
    xlim([537500 543500]);
    hold off
    saveas(gcf,'figs/stream max_extension_lstrain.png');
end


%% now bust out the corrplots

% for method comparison on node data

if methods_by_eigen

%% comp nodes
    scatr2(-inode.lambda1-inode.lambda2, -lnode.lambda1-lnode.lambda2, 'i-node eigenvalue', 'l-node eigenvalue', 'stream eigenvalues on nodes');

    scatr2(inode.lambda1.*inode.e1U, lnode.lambda1.*lnode.e1U, 'i-node e1x', 'l-node e1x', 'stream e1x on nodes');

    scatr2(inode.lambda1.*inode.e1V, lnode.lambda1.*lnode.e1V, 'i-node e1y', 'l-node e1y', 'stream e1y on nodes');

    scatr2(inode.lambda2.*inode.e2U,lnode.lambda2.*lnode.e2U, 'i-node e2x', 'l-node e2x','stream e2x on nodes');

    scatr2(inode.lambda2.*inode.e2V,lnode.lambda2.*lnode.e2V, 'i-node e2y','l-node e2y', 'stream e2y on nodes');


    %%for method comparison on itslive
    scatr2(-ilive.lambda1-ilive.lambda2,-llive.lambda1-llive.lambda2, 'i-live eigenvalue', 'l-live eigenvalue', 'stream eigenvalues on ITS LIVE');

    scatr2(ilive.lambda1.*ilive.e1U,llive.lambda1.*llive.e1U, 'i-live e1x', 'l-live e1x', 'stream e1x on ITS LIVE');
   
    scatr2(ilive.lambda1.*ilive.e1V,llive.lambda1.*llive.e1V, 'i-live e1y', 'l-live e1y', 'stream e1y on ITS LIVE');

    scatr2(ilive.lambda2.*ilive.e2U,llive.lambda2.*llive.e2U, 'i-live e2x', 'l-live e2x','stream e2x on ITS LIVE');
   
    scatr2(ilive.lambda2.*ilive.e2V,llive.lambda2.*llive.e2V, 'i-live e2y','l-live e2y', 'stream e2y on ITS LIVE');

end


if methods_by_eigen_derotated
    %% cut, derotating convolutes the tensor breakdown
end

if methods_by_eigen_norotation
    scatr2(-inode_nr.lambda1-inode_nr.lambda2, -lnode.lambda1-lnode.lambda2, 'i-node_{nr} eigenvalue', 'l-node eigenvalue', 'stream eigenvalues on nodes no rotation');

    scatr2(inode_nr.lambda1.*inode_nr.e1U, lnode.lambda1.*lnode.e1U, 'i-node_{nr} e1x', 'l-node e1x', 'stream e1x on nodes no rotation');

    scatr2(inode_nr.lambda1.*inode_nr.e1V, lnode.lambda1.*lnode.e1V, 'i-node_{nr} e1y', 'l-node e1y', 'stream e1y on nodes no rotation');

    scatr2(inode_nr.lambda2.*inode_nr.e2U,lnode.lambda2.*lnode.e2U, 'i-node_{nr} e2x', 'l-node e2x','stream e2x on nodes no rotation');

    scatr2(inode_nr.lambda2.*inode_nr.e2V,lnode.lambda2.*lnode.e2V, 'i-node_{nr} e2y','l-node e2y', 'stream e2y on nodes no rotation');

    %%for method comparison on itslive

    scatr2(-ilive_nr.lambda1-ilive_nr.lambda2,-llive.lambda1-llive.lambda2, 'i-live_{nr} eigenvalue', 'l-live eigenvalue', 'stream eigenvalues on ITS LIVE no rotation');

    scatr2(ilive_nr.lambda1.*ilive_nr.e1U,llive.lambda1.*llive.e1U, 'i-live_{nr} e1x', 'l-live e1x', 'stream e1x on ITS LIVE no rotation');
   
    scatr2(ilive_nr.lambda1.*ilive_nr.e1V,llive.lambda1.*llive.e1V, 'i-live_{nr} e1y', 'l-live e1y', 'stream e1y on ITS LIVE no rotation');

    scatr2(ilive_nr.lambda2.*ilive_nr.e2U,llive.lambda2.*llive.e2U, 'i-live_{nr} e2x', 'l-live e2x','stream e2x on ITS LIVE no rotation');
   
    scatr2(ilive_nr.lambda2.*ilive_nr.e2V,llive.lambda2.*llive.e2V, 'i-live_{nr} e2y','l-live e2y', 'stream e2y on ITS LIVE no rotation');
end

%% compare data with i method

if data_by_eigen

    scatr2(-inode.lambda1-inode.lambda2,-ilive.lambda1-ilive.lambda2, 'i-node eigenvalue', 'i-live eigenvalue', 'stream eigenvalues on i-strain');

    scatr2(inode.lambda1.*inode.e1U,ilive.lambda1.*ilive.e1U, 'i-node e1x', 'i-live e1x', 'stream e1x on i-strain');

    scatr2(inode.lambda1.*inode.e1V,ilive.lambda1.*ilive.e1V, 'i-node e1y', 'i-live e1y', 'stream e1y on i-strain');

    scatr2(inode.lambda2.*inode.e2U,ilive.lambda2.*ilive.e2U, 'i-node e2x', 'i-live e2x','stream e2x on i-strain');

    scatr2(inode.lambda2.*inode.e2V,ilive.lambda2.*ilive.e2V, 'i-node e2y','i-live e2y', 'stream e2y on i-strain');
    
    %% compare data with l method
    scatr2(-lnode.lambda1(~isnan(lnode.lambda1))-lnode.lambda2(~isnan(lnode.lambda1)), -llive.lambda1(~isnan(lnode.lambda1))-llive.lambda2(~isnan(lnode.lambda1)), 'l-node eigenvalue', 'l-live eigenvalue', 'stream eigenvalues on l-strain');

    scatr2(lnode.lambda1.*lnode.e1U, llive.lambda1.*llive.e1U, 'l-node e1x', 'l-live e1x', 'stream e1x on ITS LIVE');
   
    scatr2(lnode.lambda1.*lnode.e1V, llive.lambda1.*llive.e1V, 'l-node e1y', 'l-live e1y', 'stream e1y on ITS LIVE');

    scatr2(lnode.lambda2.*lnode.e2U, llive.lambda1.*llive.e2U, 'l-node e2x', 'l-live e2x','stream e2x on ITS LIVE');
   
    scatr2(lnode.lambda2.*lnode.e2V, llive.lambda1.*llive.e2V, 'l-node e2y','l-live e2y', 'stream e2y on ITS LIVE');

   
end

if data_by_eigen_derotated
    %% removed
end

if data_by_eigen_norotation
    scatr2(-inode_nr.lambda1-inode_nr.lambda2,-ilive_nr.lambda1-ilive_nr.lambda2, 'i-node_{nr} eigenvalue', 'i-live_{nr} eigenvalue', 'stream eigenvalues on i-strain_{nr}');

    scatr2(inode_nr.lambda1.*inode_nr.e1U,ilive_nr.lambda1.*ilive_nr.e1U, 'i-node_{nr} e1x', 'i-live_{nr} e1x', 'stream e1x on i-strain_{nr}');

    scatr2(inode_nr.lambda1.*inode_nr.e1V,ilive_nr.lambda1.*ilive_nr.e1V, 'i-node_{nr} e1y', 'i-live_{nr} e1y', 'stream e1y on i-strain_{nr}');

    scatr2(inode_nr.lambda2.*inode_nr.e2U,ilive_nr.lambda2.*ilive_nr.e2U, 'i-node_{nr} e2x', 'i-live_{nr} e2x','stream e2x on i-strain_{nr}');

    scatr2(inode_nr.lambda2.*inode_nr.e2V,ilive_nr.lambda2.*ilive_nr.e2V, 'i-node_{nr} e2y','i-live_{nr} e2y', 'stream e2y on i-strain_{nr}');
end

%% lets go back and look at the principal strain tensors, and also those without rotation
%% lets acutally look at direct comparision, direct comparison DE-Rotated by omega, and comparison with the no-rotation
%% thats a lot of output graphs. 

%% methods by principal strain tensor

if methods_by_principal

    scatr2(inode.exxp,lnode.exxp, 'i-node exxp','l-node exxp','stream principal strain rate exxp on nodes')

    scatr2(inode.eyyp,lnode.eyyp, 'i-node eyyp','l-node eyyp','stream principal strain rate eyyp on nodes')

    %%for method comparison on itslive
    scatr2(ilive.exxp,llive.exxp, 'i-live exxp','l-live exxp','stream principal strain rate exxp on ITS LIVE')

    scatr2(ilive.eyyp,llive.eyyp, 'i-live eyyp','l-live eyyp','stream principal strain rate eyyp on ITS LIVE')
    
end

if methods_by_principal_derotated
end

if methods_by_principal_norotation
    scatr2(inode_nr.exxp,lnode.exxp, 'i-node_{nr} exxp','l-node exxp','stream principal strain rate exxp on nodes no rotation')

    scatr2(inode_nr.eyyp,lnode.eyyp, 'i-node_{nr} eyyp','l-node eyyp','stream principal strain rate eyyp on nodes no rotation')

    %%for method comparison on itslive
    scatr2(ilive_nr.exxp,llive.exxp, 'i-live_{nr} exxp','l-live exxp','stream principal strain rate exxp on ITS LIVE no rotation')

    scatr2(ilive_nr.eyyp,llive.eyyp, 'i-live_{nr} eyyp','l-live eyyp','stream principal strain rate eyyp on ITS LIVE no rotation')
    
end

%% data by principal strain tensor

if data_by_principal
    %% data comparison on I-strain

    scatr2(inode.exxp,ilive.exxp, 'i-node exxp', 'i-live exxp', 'stream principal strain rate exxp using i-strain')

    scatr2(inode.eyyp,ilive.eyyp, 'i-node eyyp', 'i-live eyyp', 'stream principal strain rate eyyp using i-strain')

    %%for data comparison on L-strain

    scatr2(lnode.exxp,llive.exxp, 'l-node exxp', 'l-live exxp', 'stream principal strain rate exxp using l-strain')

    scatr2(lnode.eyyp,llive.eyyp, 'l-node eyyp', 'l-live eyyp', 'stream principal strain rate eyyp using l-strain')
end

if data_by_principlal_derotated

end

if data_by_principal_norotation
    %% data comparison on I
    scatr2(inode_nr.exxp,ilive_nr.exxp, 'i-node_{nr} exxp', 'i-live_{nr} exxp', 'stream principal strain rate exxp using i-strain no rotation')

    scatr2(inode_nr.eyyp,ilive_nr.eyyp, 'i-node_{nr} eyyp', 'i-live_{nr} eyyp', 'stream principal strain rate eyyp using i-strain no rotation')
end

