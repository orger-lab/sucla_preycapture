clear all 
close all
load('K:\pedro_sucla_prey_capture\Processed_data_Table\fishids.mat')
load('K:\pedro_sucla_prey_capture\Processed_data_Table\PreyCapture_dataTable.mat')
colororderline=[1 0 0; 0 1 0; 0 0 1];
colorordershade=[1 0.9 0.9; 0.9 1 0.9; 0.9 0.9 1];
figure
allmeans=[];
timepoint=45;
for m=1:3
data2average=Table.Rotifers_Count(fishids==m);

    
size(data2average,2)
clear dataarray
clear normdataarray
for n=1:length(data2average)
thisdata=cell2mat(data2average(n));
dataarray(1:900,n)=medfilt1(thisdata(1:900),5);
end
for n=1:size(dataarray,2)
normdataarray(:,n)=dataarray(:,n)/mean(dataarray(1:30,n));
allmeans=[allmeans mean(dataarray(1:30,n))];
end

disp('mean')
disp(mean(allmeans))
disp('std')
disp(std(allmeans))
disp('c v')
disp(std(allmeans)/mean(allmeans))

clear binnormdarray
for n=1:90
   binnormdarray(n,:)=mean(normdataarray([1:10]+(n-1)*10,:),1); 
end
if (m==1)
   WTrotifercounts= binnormdarray;
end
if (m==2)
   HETrotifercounts= binnormdarray;
end
if (m==3)
   MUTrotifercounts= binnormdarray;
end

if ismember(m,[1 3])
plot1=mean(binnormdarray(1:end,:)');
plotu=plot1+std(binnormdarray(1:end,:)')/sqrt(size(normdataarray,2));
plotd=plot1-std(binnormdarray(1:end,:)')/sqrt(size(normdataarray,2));
xs=[1:size(binnormdarray,1)]*(20/60);
fill([xs fliplr(xs)],-[plotu fliplr(plotd)]*100+100,colorordershade(:,m)', 'LineStyle','none')
hold on
plot(xs,-mean(binnormdarray(1:end,:)')*100+100,'Color',colororderline(:,m)')
xlabel('Time in Minutes')
ylabel('Reduction in rotifer count (percent of initial count')
legend({'','+/+','','-/-'})
end

data15{m}.data=binnormdarray(timepoint,:)
data15mean(m)=mean(data15{m}.data);
data15err(m)=std(data15{m}.data)/sqrt(length(data15{m}.data));

end
% 
% figure
% x=1:3;
% bar(x,1-data15mean)
% hold on
% errorbar(x,1-data15mean,data15err,data15err,'k','linestyle','none');
% set(gca,'XTickLabel',{'+/+', '+/-' ,'-/-'})
% title('Percent of rotifers eaten after 10 minutes')
% [P,H] = ranksum(data15{1}.data ,data15{2}.data )
% [P,H] = ranksum(data15{1}.data ,data15{3}.data )
% [P,H] = ranksum(data15{2}.data ,data15{3}.data )
% 
% figure
% alldata=[-data15{1}.data+1 -data15{2}.data+1 -data15{3}.data+1];
% 
% groupingvariable=[ones(size(data15{1}.data)) 2*ones(size(data15{2}.data)) 3*ones(size(data15{3}.data))];
% boxplot(alldata,groupingvariable)
% hold on
for n=1:3
   rotifercountsat15{n}.data=1-data15{n}.data; 
end
dataorder={'WT','HET','MUT'};

figure
alldata=[-data15{1}.data+1  -data15{3}.data+1];

[p,h]=ranksum(-data15{1}.data+1,-data15{3}.data+1)

groupingvariable=[zeros(size(data15{1}.data)) ones(size(data15{3}.data))];
boxplot(100*alldata,groupingvariable)
title('Reduction in rotifer count after 15 minutes')
set(gca,'XTickLabel',{'+/+','-/-'})
ylabel('Percent reduction in rotifer count')
hold on