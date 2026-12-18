/* Bundle setup: stands in for the Excel import in ImportPrg.sas (the .xls is not
   in the repo). Same column names the import produces; USCRPT points at WORK. */
libname USCRPT "%sysfunc(pathname(work))";

data USCRPT.USCReport;
	infile datalines dsd truncover;
	input State :$30. City :$30. Population1 Violent_crime Murder Robbery Aggravated_assault
	      VAR7 VAR8 Property_crime Burglary Larceny__theft Motor_vehicle_theft Arson4 c;
datalines;
ALABAMA,Birmingham2,212000,1500,30,400,900,60,55,9000,2500,5600,900,40,2014
,,213000,1450,28,380,880,62,50,8800,2400,5500,900,.,2015
,Huntsville,180000,600,10,120,420,45,40,5200,1300,3500,400,22,2014
,,182000,640,12,130,440,47,41,5100,1250,3450,400,25,2015
ALASKA,Anchorage,298000,3100,25,500,2000,500,480,12000,2300,8600,1100,150,2014
,,300000,3300,27,520,2100,520,500,12500,2400,8900,1200,160,2015
ARIZONA,Phoenix3,1500000,9000,120,2900,5000,900,850,52000,11000,34000,7000,380,2014
,,1520000,9500,130,3000,5300,950,900,51000,10500,33500,7000,400,2015
;
run;

/* ---- ImportPrg.sas, from the data step onward ---- */

data work.tempUSCR (drop = fil_state fil_city fil_population);
	 rename c = Year
	 		Population1 = Population
	 		VAR7 = Rape_Revised
	 		VAR8 = Rape_Legacy
	 		Larceny__theft = Larceny_theft
	 		Arson4 = Arson;
	 set uscrpt.USCREPORT;
	 retain fil_state fil_city fil_population;
	 if not missing (State) 
	 		then fil_state = State;
	 		State = fil_state;
	 if not missing (City)
	 		then fil_city = City;
	 		City = fil_city;
	 if not missing (Population1) 
	 		then fil_population = round(Population1+(Population1*0.0076));
	 		else Population1 = fil_population;
	 Rape = round(Sum(VAR7,VAR8));
	 City=compress(City,"0123456789");
   	 State=compress(State,"0123456789");
	 drop VAR7 VAR8;
	 output tempUSCR;
run;

proc stdize data = work.tempUSCR out = USCRPT.CleanData missing = mean reponly;
	var _numeric_;	
	format violent_crime 9. murder 9. robbery 9. aggravated_assault 9. 
		   property_crime 9. burglary 9. larceny_theft 9. motor_vehicle_theft 9. arson 9. rape 9.;
run;

proc print data = USCRPT.CleanData noobs;
run;

data USCRPT.formatdata; 
	set USCRPT.CleanData;
	total_crime_city = sum(Violent_Crime,Property_crime,arson);
	vio_crime_per = (violent_crime/total_crime_city) * 100;
	prop_crime_per = (property_crime/total_crime_city) * 100;
	arson_per = (arson/total_crime_city) * 100;
	drop murder robbery aggravated_assault burglary larceny_theft motor_vehicle_theft rape;
	format population comma9. vio_crime_per 5.2 prop_crime_per 5.2 arson_per 5.2 total_crime_city 9.;
run;

proc print data = uscrpt.formatdata noobs;
run;
