clear all
close all

timebin=0.5*700*600;
for n=1:3
thisrootpath = 'K:\pedro_sucla_prey_capture\Data\WT'
[wtevents,wtlengths,wtbouts]=processhunts(thisrootpath,[(n-1)*timebin (n)*timebin]);
% thisrootpath = 'K:\pedro_sucla_prey_capture\Data\HET'
% [hetevents,hetlengths,hetbouts]=processhunts(thisrootpath,[(n-1)*timebin (n)*timebin]);
thisrootpath = 'K:\pedro_sucla_prey_capture\Data\MUT'
[mutevents,mutlengths,mutbouts]=processhunts(thisrootpath,[(n-1)*timebin (n)*timebin]);


wtboutsrawdata{n}=wtbouts;
mutboutsrawdata{n}=mutbouts;
wtlengthrawdata{n}=wtlengths;
mutlengthrawdata{n}=mutlengths;
wteventrawdata{n}=wtevents;
muteventrawdata{n}=mutevents;

allevents(1,n)=mean(wtevents);
% allevents(2,n)=mean(hetevents);
allevents(2,n)=mean(mutevents);
alllengths(1,n)=nanmean(wtlengths);
% alllengths(2,n)=nanmean(hetlengths);
alllengths(2,n)=nanmean(mutlengths);
allbouts(1,n)=mean(wtbouts);
% allbouts(2,n)=mean(hetbouts);
allbouts(2,n)=mean(mutbouts);


alleventstd(1,n)=nanstd(wtevents)/sqrt(length(find(~isnan(wtevents))));
% alleventstd(2,n)=nanstd(hetevents)/sqrt(length(find(~isnan(hetevents))));
alleventstd(2,n)=nanstd(mutevents)/sqrt(length(find(~isnan(mutevents))));
alllengthstd(1,n)=nanstd(wtlengths)/sqrt(length(find(~isnan(wtlengths))));
% alllengthstd(2,n)=nanstd(hetlengths)/sqrt(length(find(~isnan(hetlengths))));
alllengthstd(2,n)=nanstd(mutlengths)/sqrt(length(find(~isnan(mutlengths))));
allboutstd(1,n)=nanstd(wtbouts)/sqrt(length(find(~isnan(wtbouts))));
% allboutstd(2,n)=nanstd(hetbouts)/sqrt(length(find(~isnan(hetbouts))));
allboutstd(2,n)=nanstd(mutbouts)/sqrt(length(find(~isnan(mutbouts))));

end
save('K:\pedro_sucla_prey_capture\Data\huntdata.mat','allevents','alllengths','allbouts','alleventstd','alllengthstd','allboutstd')
figure
% x=1:3;
% bar(x,allevents)
subplot(1,2,1)
errorbargroup(allevents,alleventstd)
set(gca,'XTickLabel',{'+/+','-/-'});
ylabel('Number of hunting events')
title('Number of eye convergence (hunting) events in 5 minute interval')
legend({'0-5 mins','5-10 mins','10-15 mins'})
subplot(1,2,2)
errorbargroup(alllengths*1000/700,alllengthstd)
set(gca,'XTickLabel',{'+/+','-/-'});
ylabel('Time in ms')
title('Length of hunting sequences in 5 minute intervalss')
% subplot(1,3,3)
% errorbargroup(allbouts,allboutstd)
% set(gca,'XTickLabel',{'+/+','-/-'});
% ylabel('Total number of bouts in 5 minute interval')
% title('Swimming rate')
for n=1:3
    disp(n)
    nanmedian(wteventrawdata{n})
    nanmedian(muteventrawdata{n})
   [p,h]=ranksum(wteventrawdata{n},muteventrawdata{n})
    nanmedian(wtlengthrawdata{n})
    nanmedian(mutlengthrawdata{n})
   [p,h]=ranksum(wtlengthrawdata{n},mutlengthrawdata{n})
end


wtbouts15min=wtboutsrawdata{1}+wtboutsrawdata{2}+wtboutsrawdata{3};
mutbouts15min=mutboutsrawdata{1}+mutboutsrawdata{2}+mutboutsrawdata{3};
[h,p]=ranksum(wtbouts15min,mutbouts15min)


% groupingvariable=[zeros(size(wtbouts15min)) ones(size(mutbouts15min))];
% boxplot([wtbouts15min mutbouts15min],groupingvariable)
% title('Bouts during first 15 minutes')
% set(gca,'XTickLabel',{'+/+','-/-'})
% ylabel('Number of Bouts')
% axis([0 3 0 2000])
% hold on

function [events,lengths,bouts]=processhunts(rootpath,interval)
allfish=dir(fullfile(rootpath,'*Sucla*'));
for whichfish = 1:length(allfish)
    imagepath=fullfile(rootpath, allfish(whichfish).name);
    allimages=dir(fullfile(imagepath,'0*000.png'));
    [parts]=strtok(allimages(1).name,'_');
    firstFrameNo=str2num(parts);
%     disp('firstframe')
%     disp(firstFrameNo);
    
    datapath=fullfile(rootpath, allfish(whichfish).name,'saved');
    
    mainfile=dir(fullfile(datapath,'*MAIN*'));
    load(fullfile(datapath,mainfile(1).name),'eye1THposition','eye2THposition');
    boutfile=dir(fullfile(datapath,'*BOUT*'));
    load(fullfile(datapath,boutfile(1).name),'allboutstarts','allboutends','realBodyAngles');
    debugfile=dir(fullfile(datapath,'*DEBUG*'));
    load(fullfile(datapath,debugfile(1).name),'startBufferNumber');
    startOffset=firstFrameNo-startBufferNumber;
%     disp(startOffset);
    interval=interval+startOffset;
    
    goodbouts=find((allboutstarts>20)&(allboutends<length(eye1THposition)-20));
    numbouts=length(goodbouts);

correctedeye1=mod(eye1THposition-realBodyAngles-pi/2,pi)+pi/2;
correctedeye2=mod(eye2THposition-realBodyAngles-pi/2,pi)+pi/2;
eyeconvergence=correctedeye1-correctedeye2;
convpre=zeros(size(goodbouts));
convpost=zeros(size(goodbouts));
for n=1:length(goodbouts)
    bt=goodbouts(n);
convpre(n)=mean(eyeconvergence(allboutstarts(bt)-20:allboutstarts(bt)-1));
convpost(n)=mean(eyeconvergence(allboutends(bt)+1:allboutends(bt)+20));
end
plot(convpre*180/pi,convpost*180/pi,'k.')
hold on

huntstartflag=zeros(size(convpre));
huntendflag=zeros(size(convpre));
huntseqflag=zeros(size(convpre));
ishunting=false;
prehuntflag=(convpre<-(60*pi/180));
posthuntflag=(convpost<-(60*pi/180));

if (prehuntflag(1))
    ishunting=true;
    huntstartflag(1)=1;
    huntseqflag(1)=1;
end
for n=2:length(convpost);
   if (~ishunting&posthuntflag(n))  
    huntstartflag(n)=1;
    huntseqflag(n)=1;
   end
   
   if (ishunting&~prehuntflag(n))
    huntendflag(n-1)=1;
    if posthuntflag(n)
    huntstartflag(n)=1;
    huntseqflag(n)=1;
    end
   end
    
    
   if (ishunting&prehuntflag(n))
    huntseqflag(n)=1;
    if ~posthuntflag(n)
     huntendflag(n)=1;
    end
   end
   
    if posthuntflag(n)
        ishunting=true;
    else
        ishunting=false;
    end
    
end

if (huntseqflag(end))
    huntendflag(end)=1;
end

huntstartsbouts=find(huntstartflag);
huntendbouts=find(huntendflag);


huntingflag=zeros(size(eyeconvergence));

clear truestarts trueends truelengths
for n=1:length(huntstartsbouts);
    whichsbout=goodbouts(huntstartsbouts(n));
    whichebout=goodbouts(huntendbouts(n));
    truestarts(n)=allboutstarts(whichsbout);
    trueends(n)=allboutends(whichebout);
    truelengths(n)=trueends(n)-truestarts(n);
    huntingflag(allboutstarts(whichsbout):allboutends(whichebout))=1;
end
% figure
% plot(eyeconvergence)
% hold on
% plot(huntingflag)
totalboutsinfirstXmins(whichfish)=length(find((allboutstarts<interval(2))&(allboutstarts>interval(1))));
huntingeventsinfirstXmins(whichfish)=length(find( (truestarts<interval(2))&(truestarts>interval(1))  ));
avlengthofevent(whichfish)=mean(truelengths(find( (truestarts<interval(2))&(truestarts>interval(1)) ) ));

end
bouts=totalboutsinfirstXmins;
events=huntingeventsinfirstXmins;
lengths=avlengthofevent;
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