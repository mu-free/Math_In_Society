# ShaniaThesis
A Python implementation of the four historic apportionment methods used for the US House of Representatives.  
The all-in-one apportion.py is a command-line utility which will prompt for a filename containing 
'state' names and populations and a desired number of 'representatives' to be apportioned.  
  
You can choose between 
- the original Hamilton method,
- the (large-state-preferencing) Jefferson method that superseded it
- the (less-egregiously-large-state-preferencing) Webster method that superseded Jefferson's
- the (even-less-egregiously-large-state-preferencing) Huntington-Hill method we currently use.
  
Finally, the results of whichever methods you applied can be saved in a convenient .csv format.  
Our goal for this project was to get a working function, and to illustrate a good variety of
basic data handling syntax with Python, including reading/writing data from/to files, manipulation of
dictionaries and lists, and the ubiquitous 'list comprehension' approach to mapping basic math over
numeric lists without having to use numpy for full-blown vector/matrix algebra.  

The csv files included here provide a current list of the 50 states populations and a sample of the apportionment 
output produced by apportion.py.  Note that if we'd still been using Hamilton's or Jefferson's method,
Montana would still only have 1 representative!  
