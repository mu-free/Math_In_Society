## This program was created by Shania Gardipee (UP Applied Mathematics, 2026) and Stephen Muir as part of a senior thesis.
##
## It is a command line utility that will compute and display the apportionment for a given population list
##  according to any of the desired historical apportionment methods used in the US:
##  Hamilton's method, Jefferson's method, Webster's method, or the Huntington-Hill method.
## You can select as many methods as you want, one at a time, and after ending the program the
##  results from all methods you've requested will be saved to a csv output file.
## The input population data should be in a simple text or csv format:
##      statename1,pop1
##      statename2,pop2
##      .
##      .
##      .

# It would be cool to implement tab-completion for the input prompts while the program is running!
# As first attempt though, these commands are not working to get the ability to tab-complete when inputting the file name with the population data:
# import readline
# import rlcompleter
# readline.parse_and_bind("tab: complete")

import numpy as np
import csv
import time

##This "main" part of the program reads in the data, and then dishes it to the desired method of output
popdatafilename=input("Enter the filename containing the population data: ")
#Illustrating the use of dictionaries (i.e. (key, value) ordered pairs) and extraction into lists:
fulldata=dict(csv.reader(open(popdatafilename, newline=''),delimiter=','))
statenames=list(fulldata.keys())
populations=list(fulldata.values())
populations=[int(ii) for ii in populations]
nstates=len(statenames)
nreps=int(input("Input the number of representatives to be apportioned: "))
totalpop=sum(populations)

## Here are the self-contained functions for each of the apportionment methods

def hamilton(nreps,populations,totalpop):
    rawquotas=[nreps*ii/totalpop for ii in populations]
    lowerquotas=[np.floor(ii) for ii in rawquotas]
    remainders=[ii-np.floor(ii) for ii in rawquotas]
    nextra=int(nreps-sum(lowerquotas))
    sr=list(np.sort(remainders))
    ii=0
#A BUG was fixed here: if two states have exactly the same remainder that places on the biggest list, 
# the method was breaking and giving both states TWO additional reps.
#While thinking about how to fix this, we also realize that Hamilton's method intrinsically breaks
# if there are two states with same remainder that is largest but only 1 extra rep left.
#This was the original way, that couldn't deal with ties in the remainders-
#   for ii in range(0,nextra):
#       currentbiggest=sr.pop()
#       for jj in range(0,nstates):
#           if remainders[jj]==currentbiggest:
#               lowerquotas[jj]=lowerquotas[jj]+1
#This is the working fix, that should accommodate ties in the remainders-
    while ii<nextra:
        currentbiggest=sr.pop()
        for jj in range(0,nstates):
            if remainders[jj]==currentbiggest:
                lowerquotas[jj]=lowerquotas[jj]+1
                ii=ii+1
    return([int(ii) for ii in lowerquotas])

def jefferson(nreps,populations,totalpop):
    fracts=[ii/totalpop for ii in populations]
    quotas=[y*nreps for y in fracts]
    while sum([np.floor(ii) for ii in quotas])<nreps:
        quotas=[1.001*ii for ii in quotas]
    return([int(np.floor(ii)) for ii in quotas])

def webster(nreps,populations,totalpop):
    divisor=(totalpop/nreps)
    quotas=[ii/divisor for ii in populations]
    rounded=[int(np.floor(ii+.5)) for ii in quotas]
    while sum(rounded)!=nreps:
        if sum(rounded)<nreps:
            divisor=.999*divisor
        else:
            divisor=1.001*divisor
        quotas=[ii/divisor for ii in populations]
        rounded=[int(np.floor(ii+.5)) for ii in quotas]
    return(rounded)
#In some unusual cases, we may get stuck leap-frogging back and forth.
#The below lines were used for debugging, to slow down the loop and see each round's output
# print(quotas)
# time.sleep(.5)
#Simple fix would be to refine it to something like .99999999*divisor
# if we can detect that the back-and-forth problem is happening;
# while in other cases it may truly be impossible to reach a final apportionment?
#Consider inserting a check for whether we're repeating the same over/under quota totals to then 
# bump down to a finer inflation/deflation multiplier return(rounded)

def hhround(x):
    if x>(np.floor(x)*np.ceil(x))**.5:
        return np.ceil(x)
    else:
        return np.floor(x)

def hh(nreps,populations,totalpop):
    divisor=(totalpop/nreps)
    quotas=[ii/divisor for ii in populations]
    rounded=[hhround(ii) for ii in quotas]
    while sum(rounded)!=nreps:
        if sum(rounded)<nreps:
            divisor=.9999*divisor
        else:
            divisor=1.0001*divisor
        quotas=[ii/divisor for ii in populations]
        rounded=[hhround(ii) for ii in quotas]
    return([int(ii) for ii in rounded])

##Now resuming the main control flow of the program, looping through a cycle of
##prompting for a method, computing and storing the results, and then prompting again for whether to continue.
headerlist=["State","Population"]
outputlist=[[x] for x in populations]
another=1
while another==1:
    method=input("Which apportionment method would you like to use? (Hamilton(h), Jefferson(j), Webster(w), or Huntington-Hill(hh)): ")
    if method=="h":
        output=hamilton(nreps,populations,totalpop) 
        print("\nResult using Hamilton's method:") 
        print(dict(zip(statenames,output)))
        headerlist=headerlist+["Hamilton"]
        
    elif method=="j":
        output=jefferson(nreps,populations,totalpop)
        print("\nResult using Jefferson's method:")
        print(dict(zip(statenames,output)))
        headerlist=headerlist+["Jefferson"]

    elif method=="w":
        output=webster(nreps,populations,totalpop)
        print("\nResult using Webster's method:")
        print(dict(zip(statenames,output)))
        headerlist=headerlist+["Webster"]

    elif method=="hh":
        output=hh(nreps,populations,totalpop)
        print("\nResult Using Huntington-Hill's method:")
        print(dict(zip(statenames,output)))
        headerlist=headerlist+["Huntington-Hill"]
    else:
        print("Please enter one of 'Hamilton(h), Jefferson(j), Webster(w), or Huntington-Hill(hh)': ")

    for ii in range(nstates):
        outputlist[ii]=outputlist[ii]+[output[ii]]
    another=int(input("\nEnter 1 to try another method or 0 to finish: "))

savename=input("\nEnter a filename to save the results (or leave blank to not save): ")
if not savename == "":
    outputwriter=csv.writer(open(savename,'w',newline=''),delimiter=',')
    outputwriter.writerow(headerlist)
    for ii in range(nstates):
        outputwriter.writerow([statenames[ii]]+outputlist[ii])
