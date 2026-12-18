/* Bundle setup: stands in for the tables that ImportPrg.sas and Obj1andobj2.sas build
   from the Excel report (the workbook is not in the repo). USCRPT points at WORK. */
libname USCRPT "%sysfunc(pathname(work))";

data USCRPT.CleanData;
	infile datalines dsd truncover;
	input State :$30. City :$30. Year Population Violent_Crime Murder Robbery Aggravated_assault
	      Property_Crime Arson Rape;
datalines;
MISSISSIPPI,Jackson,2014,173000,1100,20,300,700,5000,12,150
MISSISSIPPI,Gulfport,2014,70000,300,5,60,200,2600,5,78
WASHINGTON,Seattle,2014,660000,3300,25,1100,1800,32000,40,960
WASHINGTON,Spokane,2014,210000,1500,15,350,900,14000,30,420
NEW MEXICO,Albuquerque,2014,555000,6300,35,1600,3800,32000,60,960
NEW MEXICO,Las Cruces,2014,100000,700,5,150,420,4900,9,147
OHIO,Columbus,2014,850000,4800,80,2200,2000,36000,70,1080
OHIO,Toledo,2014,280000,2900,40,900,1700,15000,20,450
MISSISSIPPI,Jackson,2015,174730,1166,20,300,700,5300,12,150
MISSISSIPPI,Gulfport,2015,70700,279,5,60,200,2418,4,78
WASHINGTON,Seattle,2015,666600,3498,25,1100,1800,33920,42,960
WASHINGTON,Spokane,2015,212100,1395,15,350,900,13020,27,420
NEW MEXICO,Albuquerque,2015,560550,6678,35,1600,3800,33920,63,960
NEW MEXICO,Las Cruces,2015,101000,651,5,150,420,4557,8,147
OHIO,Columbus,2015,858500,5088,80,2200,2000,38160,74,1080
OHIO,Toledo,2015,282800,2697,40,900,1700,13950,18,450
;
run;

data USCRPT.formatdata;
	set USCRPT.CleanData;
	total_crime_city = sum(Violent_Crime,Property_crime,arson);
	vio_crime_per = (violent_crime/total_crime_city) * 100;
	prop_crime_per = (property_crime/total_crime_city) * 100;
	arson_per = (arson/total_crime_city) * 100;
	Vio_Crime_Rate = (Violent_Crime/Population)*100000;
	Pro_Crime_Rate = (Property_Crime/Population)*100000;
	Arson_Crime_Rate = (Arson/Population)*100000;
	Tot_Crime_Rate = (Total_Crime_City/Population)*100000;
run;

/* state totals: the PROC TABULATE step from Obj1andobj2.sas, unchanged */
proc tabulate data = USCRPT.formatdata out = uscrpt.tot_crime_state order=data format = comma10.;
title 'Total crime count for each state per year';
	 class State Year;
	 var population violent_Crime property_crime arson total_crime_city;
	table state all,year*((population*(SUM='')) (violent_Crime*(SUM='')) (property_crime*(SUM='')) 
		  (arson*(SUM='')) (total_crime_city*(SUM=''))); 
	RUN;

/* ---- BarChart.sas, unchanged ---- */

/* sort dataset for top violent crime cities based on year*/
/*Highest crime in 2014 and 2015*/
proc sort data = uscrpt.formatdata out = work.violent_crime_desc;
	by descending tot_crime_rate;
run;

proc print data = work.violent_crime_desc (obs = 6);
	var state city year vio_crime_rate pro_crime_rate arson_crime_rate tot_crime_rate;
		where year = 2014;
run;



/* Program to generate Bar Charts*/

proc print data = uscrpt.tot_crime_state;
run;


data uscrpt.tot_crime_state_rate;
set uscrpt.tot_crime_state;
	tot_crime_state_rate = (total_crime_city_sum/Population_sum)*100000;
	format tot_crime_state_rate comma10.;
run;


data uscrpt.tot_crime_state_rate;
set uscrpt.tot_crime_state;
	violent_crime_rate = (violent_crime_sum/Population_sum)*100000;
	Property_crime_rate = (Property_crime_sum/Population_sum)*100000;
	Arson_Crime_rate = (Arson_sum/Population_sum)*100000;
	drop _TYPE_ _PAGE_ _TABLE_ population_sum total_crime_city_sum tot_crime_state_rate
		 violent_crime_sum property_crime_sum arson_sum violent_crime_per property_crime_per arson_crime_per;
	format violent_crime_rate comma10. property_crime_rate comma10. arson_crime_rate comma10.;
	where State in ('MISSISSIPPI','WASHINGTON','NEW MEXICO');
run;

Proc sort data = uscrpt.tot_crime_state_rate out = uscrpt.tot_crime_state_rate;
by State descending state;
run;



title 'Top three States with Highest Crime Rate for year 2014 and 2015';
proc print data = uscrpt.tot_crime_state_rate label noobs;
label violent_crime_rate = 'Violent Crime Rate'
	  property_crime_rate = 'Property Crime Rate'
	  arson_crime_rate = 'Arson Crime Rate';
run;

data uscrpt.tot_crime_state_rate;
set uscrpt.tot_crime_state_rate;
	label violent_crime_rate = 'Violent Crime Rate' 
		  property_crime_rate = 'Property Crime Rate'
	  	  arson_crime_rate = 'Arson Crime Rate';
run;
	  	  
proc contents data = uscrpt.tot_crime_state_rate;
run;

proc tabulate data = uscrpt.tot_crime_state_rate out = uscrpt.tot_crime_state_rate_tab format = comma10.;
title 'Crime rate details for States New Mexico, Mississippi, Washington for years 2014 and 2015';
class State Year;
	var violent_crime_rate property_crime_rate arson_crime_rate;
	table state all, year*((Violent_crime_rate*(SUM = '')) (property_crime_rate*(SUM = '')) (arson_crime_rate*(SUM = '')));
run;



PROC SGPLOT DATA = uscrpt.tot_crime_state_rate;
	VBAR STATE / RESPONSE = Violent_crime_rate GROUP = YEAR GROUPDISPLAY=CLUSTER DATASKIN= sheen ;
	YAXIS LABEL = 'Crime Rate per 100,000';
 	TITLE 'Violent Crime rate by state for the year 2014 and 2015';
RUN;
QUIT;

PROC SGPLOT DATA = uscrpt.tot_crime_state_rate;
	VBAR STATE / RESPONSE = Property_crime_rate GROUP = YEAR GROUPDISPLAY=CLUSTER DATASKIN= sheen ;
	YAXIS LABEL = 'Crime Rate per 100,000';
 	TITLE 'Property Crime rate by state for the year 2014 and 2015';
RUN;
QUIT;


PROC SGPLOT DATA = uscrpt.tot_crime_state_rate;
	VBAR STATE / RESPONSE = Arson_crime_rate GROUP = YEAR GROUPDISPLAY=CLUSTER DATASKIN= sheen ;
	YAXIS LABEL = 'Crime Rate per 100,000';
 	TITLE 'Arson Crime rate by state for the year 2014 and 2015';
RUN;
QUIT;

proc print data = uscrpt.cleandata;
run;


proc sql;
create table crimedata2014 as
select distinct(state),year,SUM(Population) as Population,SUM(Murder) as Murder,SUM(Robbery)as Robbery,
		SUM(Aggravated_Assault)as AggravatedAssault,SUM(Rape)as Rape from uscrpt.cleandata where 
		state in ('NEW MEXICO','MISSISSIPPI','WASHINGTON') and year = 2014 group by State;
run;

proc sql;
create table crimedata2015 as
select distinct(state),year,SUM(Population) as Population,SUM(Murder) as Murder,SUM(Robbery)as Robbery,
		SUM(Aggravated_Assault)as AggravatedAssault,SUM(Rape)as Rape from uscrpt.cleandata where 
		state in ('NEW MEXICO','MISSISSIPPI','WASHINGTON') and year = 2015 group by State;
run;


