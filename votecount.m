%%
% Octave/Matlab Implementation of Ranked Choice Voting Methods.  2026 Stephen R. Muir.
% Developed with Octave on Trisquel GNU/Linux.  The Four Essential Software Freedoms apply to this .m file.
%%
% The input matrix should be a "preference schedule" 
%  containing in each row a distinct permutation of the 1,...,N_candidates, 
%  followed by a positive integer count.
% The respective outputs represent: 
%  a plurality count vector Plu,
%  a Borda count score vector Bor,
%  an instant runoff final runoff count Irv,
%   (consider whether returning the whole sequence of counts from Plu, ... ,Irv 
%    would be useful to be able to quickly see how the runoffs played out),
%  a Copelands tally vector Cop.
function [Plu,Bor,Irv,Cop]=votecount(prefs)
% Pull out relevant pieces from the input preference schedule for convenience
ncands=size(prefs,2)-1;
nperms=size(prefs,1);
perms=prefs(:,1:ncands);
counts=prefs(:,ncands+1);

% Plurality
Plu=zeros(1,ncands);
for ii=1:ncands
	Plu(ii)=sum(prefs(find(prefs(:,1)==ii),ncands+1));
end

% Borda Count
Bor=zeros(1,ncands);
for ii=1:ncands
	ptsvec=zeros(nperms,1);
	for jj=1:nperms
		ptsvec(jj)=ncands+1-find(perms(jj,:)==ii);
	end
	Bor(ii)=ptsvec'*counts;
end

% Instant Runoff
% For now this one assumes there won't be a tie for least popular, 
%  otherwise i guess the one appearing first on the candidate list will be cut 

% Taking copies of our data that'll need to be destructively handled for irv:
IrvTable=perms
Irv=Plu
while sum(isnan(Irv))<ncands-2
	[mincount,elimd]=min(Irv);
	Irv(elimd)=NaN;
	for ii=1:nperms
		elimslot=find(IrvTable(ii,:)==elimd);
		newrow=[IrvTable(ii,1:(elimslot-1)),IrvTable(ii,(elimslot+1):ncands),0];
		IrvTable(ii,:)=newrow;
		if elimslot==1
			Irv(IrvTable(ii,1))+=counts(ii);
		end
	end
	IrvTable
	Irv
end

% Copeland's Method
Cop=zeros(1,ncands);
for ii=1:ncands
	for jj=(ii+1):ncands
		ipos=zeros(nperms,1);
		jpos=zeros(nperms,1);
		for kk=1:nperms
			ipos(kk)=find(perms(kk,:)==ii);
			jpos(kk)=find(perms(kk,:)==jj);
		end
		iscore=sum(counts(find(ipos<jpos)));
		jscore=sum(counts(find(jpos<ipos)));
		if iscore>jscore
			Cop(ii)+=1;
		else if jscore>iscore
		Cop(jj)+=1;
		else 
		Cop(ii)+=1/2;
		Cop(jj)+=1/2;
		end
		end
	end
end
