% This funtion inputs 
%_nreps_ the number of desired "representatives" to be apportioned
%_popvec_ a vector of "populations" to serve as the basis for proportionate representation
%_whichmethods_ a 1x5 vector of 0/1s representing which of the methods [hamilton,jefferson,webster,hunt-hill,lownde] you want to use.
% The output contains the apportionment results for the selected methods row-wise as an N_methods x N_states matrix.

function output=apportion(nreps,popvec,whichmethods)

nstates=length(popvec);
output=zeros(sum(whichmethods),nstates);
% the _multiplier_ is the basic "rate" of representatives per citizen, typically a very small fraction
multiplier=nreps/sum(popvec);
%  Note that _lowerquotavec_ is redefined with each method, but _popvec_ and _quotavec_ always keep their original values
quotavec=multiplier*popvec;
outputrowcounter=1;

if whichmethods(1)==1
	lowerquotavec=floor(quotavec);
	fractionalparts=quotavec-lowerquotavec;
	[sortedfractionalparts,sortorder]=sort(fractionalparts,"descend");
	nextra=nreps-sum(lowerquotavec);
	lowerquotavec(sortorder(1:nextra))++;
	output(outputrowcounter,:)=lowerquotavec;
	outputrowcounter++;
end

if whichmethods(2)==1
	lowerquotavec=floor(quotavec);
	while sum(lowerquotavec)<nreps
		multiplier=multiplier*1.001;
		newquotavec=popvec*multiplier;
		lowerquotavec=floor(newquotavec);
	end
	output(outputrowcounter,:)=lowerquotavec;
	outputrowcounter++;
end

if whichmethods(3)==1
	lowerquotavec=floor(quotavec);
	roundedquotavec=lowerquotavec+floor(2*(quotavec-lowerquotavec));
	usedreps=sum(roundedquotavec);
	while ~(usedreps==nreps)
		if usedreps<nreps
			multiplier=multiplier*1.001;
		else
			multiplier=multiplier/1.001;
		end
		newquotavec=popvec*multiplier;
		lowerquotavec=floor(newquotavec);
		roundedquotavec=lowerquotavec+floor(2*(newquotavec-lowerquotavec));
		usedreps=sum(roundedquotavec);
	end
	output(outputrowcounter,:)=roundedquotavec;
	outputrowcounter++;
end

if whichmethods(4)==1
	lowerquotavec=floor(quotavec);
	fractionparts=quotavec-lowerquotavec;
	geomeans=sqrt(lowerquotavec.*(lowerquotavec+1));
	roundups=fractionparts>geomeans;
	roundedquotavec=lowerquotavec+roundups;
	usedreps=sum(roundedquotavec);
	while ~(usedreps==nreps)
		if usedreps<nreps
			multiplier=multiplier*1.001;
		else
			multiplier=multiplier/1.001;
		end
		newquotavec=popvec*multiplier;
		lowerquotavec=floor(newquotavec);
		fractionparts=quotavec-lowerquotavec;
		geomeans=sqrt(lowerquotavec.*(lowerquotavec+1));
		roundups=fractionparts>geomeans;
		roundedquotavec=lowerquotavec+roundups;
		usedreps=sum(roundedquotavec);
	end
	output(outputrowcounter,:)=roundedquotavec;
	outputrowcounter++;
end

if whichmethods(5)==1
	lowerquotavec=floor(quotavec);
	nextra=nreps-sum(lowerquotavec);
	adjustedfractionpart=(quotavec-lowerquotavec)./lowerquotavec;
	[sortedfracs,sortorder]=sort(adjustedfractionpart,"descend");
	lowerquotavec(sortorder(1:nextra))++;
	output(outputrowcounter,:)=lowerquotavec;
end

end
