clear all
close all
% 
allboutfreq=zeros(11,2);
allbouttotal=zeros(11,2);

timeLimit=900*700;
thisroot = 'K:\pedro_sucla_prey_capture\Data\WT'
[wtavnumber,wtavfreq,wtrawnumber,wtrawfreq]=getboutdistributions(thisroot,[0 timeLimit]);

allbouttotal(:,1)=wtavnumber;
allboutfreq(:,1)=wtavfreq;
allbouttotalerr(:,1)=std(wtrawnumber,0,1)/sqrt(size(wtrawnumber,1));
allboutfreqerr(:,1)=std(wtrawfreq,0,1)/sqrt(size(wtrawfreq,1));

% thisroot = 'K:\pedro_sucla_prey_capture\Data\HET'
% [hetavnumber,hetavfreq,hetrawnumber,hetrawfreq]=getboutdistributions(thisroot,[0 timeLimit]);
% 
% allbouttotal(:,2)=hetavnumber;
% allboutfreq(:,2)=hetavfreq;
% allbouttotalerr(:,2)=std(hetrawnumber,0,1)/sqrt(size(hetrawnumber,1));
% allboutfreqerr(:,2)=std(hetrawfreq,0,1)/sqrt(size(hetrawfreq,1));

thisroot = 'K:\pedro_sucla_prey_capture\Data\MUT'
[mutavnumber,mutavfreq,mutrawnumber,mutrawfreq]=getboutdistributions(thisroot,[0 timeLimit]);

allbouttotal(:,2)=mutavnumber;
allboutfreq(:,2)=mutavfreq;
allbouttotalerr(:,2)=std(mutrawnumber,0,1)/sqrt(size(mutrawnumber,1));
allboutfreqerr(:,2)=std(mutrawfreq,0,1)/sqrt(size(mutrawfreq,1));
figure
% subplot(1,2,1)
% errorbargroup(allboutfreq,allboutfreqerr)
% set(gca,'XTickLabel',{'Burst','O-Bend','J Turn','SLC','Slow 1','RT','Slow 2','LLC','AS','SAT','HAT'})
% legend({'+/+','-/-'})
% title('Bout Type Distributions in first 15 minutes')

% subplot(1,2,2)
errorbargroup(allbouttotal,allbouttotalerr)
set(gca,'XTickLabel',{'Burst','O-Bend','J Turn','SLC','Slow 1','RT','Slow 2','LLC','AS','SAT','HAT'})
legend({'+/+','-/-'})
title('Bout Type Totals in first 15 minutes')

function [avnumber,avfreq,rawnumber,rawfreq]=getboutdistributions(rootpath,interval)

allfish=dir(fullfile(rootpath,'*Sucla*'));
allnums=zeros(1,11);
alltots=zeros(1,11);
numfish=length(allfish)
for whichfish = 1:numfish
   
    imagepath=fullfile(rootpath, allfish(whichfish).name);
    allimages=dir(fullfile(imagepath,'0*000.png'));
    [parts]=strtok(allimages(1).name,'_');
    firstFrameNo=str2num(parts);
    
    datapath=fullfile(rootpath, allfish(whichfish).name,'saved');
    
    debugfile=dir(fullfile(datapath,'*DEBUG*'));
    load(fullfile(datapath,debugfile(1).name),'startBufferNumber');
    startOffset=firstFrameNo-startBufferNumber;
%     disp(startOffset);
    interval=interval+startOffset;
    
    allcamlogs=dir(fullfile(datapath,'*BOUT*'));
    load(fullfile(datapath,allcamlogs(1).name));
    intervalboutCat=boutCat(find((allboutstarts>interval(1))&(allboutstarts<interval(2))));
    
    [nums,bins]=hist(boutCat,3:13);
%     allnums=allnums+nums'/(sum(nums));
%     alltots=alltots+nums';
    if (whichfish==1)
        allnums=nums/(sum(nums));
        alltots=nums;
    else
        allnums=[allnums;nums/(sum(nums))];
        alltots=[alltots;nums];
    end
% a = txt2mat(fullfile(datapath,datafile));
end
avnums=mean(allnums,1);
avtots=mean(alltots,1);
avnumber=avtots;
avfreq=avnums;
rawnumber=alltots;
rawfreq=allnums;
return
end




function []=errorbargroup(data2plot,errors)

b = bar(data2plot, 'grouped');
hold on
% Calculate the number of groups and number of bars in each group
[ngroups,nbars] = size(data2plot);
% Get the x coordinate of the bars
x = nan(nbars, ngroups);
for i = 1:nbars
    x(i,:) = b(i).XEndPoints;
end
% Plot the errorbars
errorbar(x',data2plot,errors,'k','linestyle','none');
hold off

return
end